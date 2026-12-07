import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/body_plan.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';
import 'page_nutrition_percent.dart';

/// 目标体重与减重/增重计划 —— 对应原工程
/// `pages/body/page_target_weight.dart` + `pages/body/body_plan_view.dart`
class TargetPlanPage extends StatefulWidget {
  const TargetPlanPage({super.key});

  @override
  State<TargetPlanPage> createState() => _TargetPlanPageState();
}

class _TargetPlanPageState extends State<TargetPlanPage> {
  late double _target;
  double _speed = 0.5;
  BodyPlan? _plan;
  bool _saving = false;

  static const List<(double, String)> _speeds = <(double, String)>[
    (0.25, '稳（0.25 kg/周）'),
    (0.5, '适中（0.5 kg/周）'),
    (0.75, '较快（0.75 kg/周）'),
    (1.0, '快（1 kg/周）'),
  ];

  @override
  void initState() {
    super.initState();
    final double w = context.read<ProfileModel>().profile.weight;
    _plan = LocalRepository.I.bodyPlan();
    _target = _plan?.targetWeight ?? (w > 0 ? w - 3 : 60);
    if (_plan != null && _plan!.speed > 0) _speed = _plan!.speed;
  }

  String _today() {
    final DateTime d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  String _dateAfter(double weeks) {
    final DateTime d = DateTime.now().add(
      Duration(days: (weeks * 7).round()),
    );
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    final profile = context.read<ProfileModel>().profile;
    final double w = profile.weight;
    if (_target <= 0) {
      _toast('目标体重需大于 0', error: true);
      return;
    }
    if ((_target - w).abs() < 0.2) {
      _toast('目标与当前体重几乎相同，不需要新建计划', error: true);
      return;
    }
    setState(() => _saving = true);
    final double delta = (_target - w).abs();
    final double weeks = delta / _speed;
    final BodyPlan plan = BodyPlan(
      planId: _plan?.planId ?? DateTime.now().millisecondsSinceEpoch.remainder(1 << 30),
      aimType: _target < w ? 1 : 2, // 1 减脂 / 2 增重
      aimValue: _target,
      currentWeight: w,
      targetWeight: _target,
      startWeight: _plan?.startWeight ?? w,
      startDate: _plan?.startDate ?? _today(),
      endDate: _dateAfter(weeks),
      speed: _speed,
      isFinished: false,
    );
    await LocalRepository.I.saveBodyPlan(plan);
    await context.read<ProfileModel>().patch((p) => p.copyWith(targetWeight: _target));
    if (!mounted) return;
    setState(() {
      _saving = false;
      _plan = plan;
    });
    _toast('计划已保存');
  }

  Future<void> _remove() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('结束计划'),
        content: const Text('确认结束当前目标计划吗？已有记录不受影响。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('结束'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalRepository.I.removeBodyPlan();
    if (!mounted) return;
    setState(() => _plan = null);
    _toast('已结束计划');
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        backgroundColor: error ? AppColors.error : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>().profile;
    final double w = profile.weight;
    final double delta = _target - w;
    final bool cut = delta < 0;
    final double weeks = _speed <= 0 ? 0 : delta.abs() / _speed;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('目标与计划'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          if (_plan != null)
            IconButton(
              tooltip: '结束计划',
              onPressed: _remove,
              icon: const Icon(Icons.flag_outlined, color: AppColors.error),
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '保存中…' : '保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          // ── 当前进度 ──
          if (_plan != null) ...<Widget>[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text('当前计划',
                          style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
                      const Spacer(),
                      PillTag(
                        text: _plan!.aimType == 1 ? '减脂' : '增重',
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _planRow('起始', '${_plan!.startWeight.toStringAsFixed(1)} kg',
                      '${_plan!.startDate}'),
                  _planRow('现在', '${_plan!.currentWeight.toStringAsFixed(1)} kg',
                      '目标 ${_plan!.targetWeight.toStringAsFixed(1)} kg'),
                  _planRow('预计完成', _plan!.endDate,
                      '按 ${_plan!.speed.toStringAsFixed(2)} kg/周'),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: LocalRepository.I.planProgress(_plan!),
                      minHeight: 8,
                      backgroundColor: AppColors.primaryWash,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '已完成 ${(LocalRepository.I.planProgress(_plan!) * 100).toStringAsFixed(0)}%',
                    style: AppTextStyle.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // ── 设置目标 ──
          SectionTitle(title: _plan == null ? '设定目标' : '调整目标'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('当前体重',
                        style: AppTextStyle.label.copyWith(fontSize: 11.5)),
                    const Spacer(),
                    Text('${w.toStringAsFixed(1)} kg',
                        style: AppTextStyle.label.copyWith(
                          fontSize: 12,
                          color: AppColors.primaryDeep,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Text('目标体重',
                        style: AppTextStyle.label.copyWith(fontSize: 11.5)),
                    const Spacer(),
                    Text('${_target.toStringAsFixed(1)} kg',
                        style: AppTextStyle.titleSmall.copyWith(
                          fontSize: 16,
                          color: cut ? AppColors.primaryDeep : AppColors.fat,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
                Slider(
                  value: _target.clamp(w - 30, w + 20),
                  min: (w - 30).clamp(30, 200),
                  max: (w + 20).clamp(40, 220),
                  divisions: 100,
                  label: '${_target.toStringAsFixed(1)} kg',
                  activeColor: cut ? AppColors.primary : AppColors.fat,
                  onChanged: (double v) => setState(() => _target = v),
                ),
                Row(
                  children: <Widget>[
                    Text(
                      delta.abs() < 0.05
                          ? '与当前体重相同'
                          : '${cut ? "减" : "增"} ${delta.abs().toStringAsFixed(1)} kg',
                      style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                    ),
                    const Spacer(),
                    Text(
                      weeks <= 0 ? '—' : '约 ${weeks.toStringAsFixed(0)} 周',
                      style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle(title: '节奏'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: <Widget>[
                for (final (double, String) e in _speeds)
                  RadioListTile<double>(
                    value: e.$1,
                    groupValue: _speed,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.$2,
                        style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5)),
                    subtitle: Text(
                      e.$1 > 0.5
                          ? '较快，需更严格控制饮食，建议有运动基础'
                          : (e.$1 < 0.4 ? '最稳妥，容易坚持' : '常见推荐节奏'),
                      style: AppTextStyle.caption.copyWith(fontSize: 10),
                    ),
                    onChanged: (double? v) {
                      if (v == null) return;
                      setState(() => _speed = v);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const NutritionPercentPage()),
            ),
            icon: const Icon(Icons.pie_chart_outline, size: 16),
            label: const Text('设置营养比例'),
          ),
          const SizedBox(height: 16),
          GreenButton(text: _saving ? '保存中…' : '保存计划', onTap: _saving ? null : _save),
        ],
      ),
    );
  }

  Widget _planRow(String label, String value, String sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 64,
            child: Text(label,
                style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
          ),
          Text(value,
              style: AppTextStyle.bodyMedium.copyWith(fontSize: 12)),
          const Spacer(),
          Text(sub,
              style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
        ],
      ),
    );
  }
}
