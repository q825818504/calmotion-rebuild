import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';

/// 营养比例编辑 —— 对应原工程 `pages/body/nutrition_percent_edit.dart`
///
/// 三项百分比之和固定 100%：调整其中一项，另外两项按原比例缩放。
/// 同时显示对应的克数与热量，方便判断是否合理。
class NutritionPercentPage extends StatefulWidget {
  const NutritionPercentPage({super.key});

  @override
  State<NutritionPercentPage> createState() => _NutritionPercentPageState();
}

class _NutritionPercentPageState extends State<NutritionPercentPage> {
  late double _carb;
  late double _protein;
  late double _fat;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileModel>().profile;
    _carb = p.carbPercent.clamp(0.0, 1.0);
    _protein = p.proteinPercent.clamp(0.0, 1.0);
    _fat = p.fatPercent.clamp(0.0, 1.0);
    _normalize(keep: _carb);
  }

  /// 调整 [keep] 那一项后，把其余两项按原比例缩放到剩余份额
  void _normalize({required double keep}) {
    // 剩下的两项按比例分
    final double rest = 1 - keep;
    final double other = _carb + _protein + _fat - keep;
    if (other <= 0.0001) {
      _carb = 1 / 3;
      _protein = 1 / 3;
      _fat = 1 / 3;
      return;
    }
    if (keep == _carb) {
      final double s = _protein + _fat == 0 ? 0.5 : _protein / (_protein + _fat);
      _protein = rest * s;
      _fat = rest * (1 - s);
    } else if (keep == _protein) {
      final double s = _carb + _fat == 0 ? 0.5 : _carb / (_carb + _fat);
      _carb = rest * s;
      _fat = rest * (1 - s);
    } else {
      final double s = _carb + _protein == 0 ? 0.5 : _carb / (_carb + _protein);
      _carb = rest * s;
      _protein = rest * (1 - s);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await context.read<ProfileModel>().patch((p) => p.copyWith(
          carbPercent: _carb,
          proteinPercent: _protein,
          fatPercent: _fat,
        ));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('已更新营养比例'),
        duration: Duration(seconds: 2),
      ));
  }

  void _preset(String name, double c, double p, double f) {
    setState(() {
      _carb = c;
      _protein = p;
      _fat = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>().profile;
    final double kcal = profile.caloriePlan;

    // 碳 4 kcal/g，蛋 4 kcal/g，脂 9 kcal/g
    final double carbG = kcal * _carb / 4;
    final double proteinG = kcal * _protein / 4;
    final double fatG = kcal * _fat / 9;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('营养比例'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '保存中…' : '保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('按每日 ${kcal.toStringAsFixed(0)} kcal 预算计算',
                    style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
                const SizedBox(height: 12),
                _bar('碳水', _carb, carbG, 4, AppColors.carb, (double v) {
                  setState(() {
                    _carb = v;
                    _normalize(keep: v);
                  });
                }),
                _bar('蛋白质', _protein, proteinG, 4, AppColors.protein, (double v) {
                  setState(() {
                    _protein = v;
                    _normalize(keep: v);
                  });
                }),
                _bar('脂肪', _fat, fatG, 9, AppColors.fat, (double v) {
                  setState(() {
                    _fat = v;
                    _normalize(keep: v);
                  });
                }),
                const Divider(height: 22),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('合计',
                          style: AppTextStyle.label.copyWith(fontSize: 11.5)),
                    ),
                    Text(
                      '${((_carb + _protein + _fat) * 100).toStringAsFixed(0)}%',
                      style: AppTextStyle.label.copyWith(
                        fontSize: 12,
                        color: AppColors.primaryDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SectionTitle(title: '常见配比'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _presetChip('均衡 56/16/28', 0.56, 0.16, 0.28),
              _presetChip('高蛋白 45/30/25', 0.45, 0.30, 0.25),
              _presetChip('低碳 30/30/40', 0.30, 0.30, 0.40),
              _presetChip('生酮 10/25/65', 0.10, 0.25, 0.65),
              _presetChip('增肌 50/25/25', 0.50, 0.25, 0.25),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.info_outline, size: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '换算按每克碳水/蛋白 4 kcal、脂肪 9 kcal。\n'
                    '一般建议蛋白质占总热量 15~25%（增肌可到 30%），'
                    '脂肪不低于 20%，其余给碳水。\n'
                    '比例只影响「营养分析」里的目标线，不会自动改你的记录。',
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.65,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GreenButton(text: _saving ? '保存中…' : '保存', onTap: _saving ? null : _save),
        ],
      ),
    );
  }

  Widget _presetChip(String label, double c, double p, double f) {
    final bool on = (_carb - c).abs() < 0.02 &&
        (_protein - p).abs() < 0.02 &&
        (_fat - f).abs() < 0.02;
    return GestureDetector(
      onTap: () => _preset(label, c, p, f),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: on ? AppColors.primary : AppColors.primaryWash,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyle.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: on ? Colors.white : AppColors.primaryDeep,
          ),
        ),
      ),
    );
  }

  Widget _bar(
    String label,
    double value,
    double grams,
    double kcalPerG,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(label, style: AppTextStyle.label.copyWith(fontSize: 11.5)),
              const Spacer(),
              Text(
                '${(value * 100).toStringAsFixed(0)}% · '
                '${grams.toStringAsFixed(0)}g · '
                '${(grams * kcalPerG).toStringAsFixed(0)} kcal',
                style: AppTextStyle.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
          Slider(
            value: value.clamp(0.05, 0.85),
            min: 0.05,
            max: 0.85,
            divisions: 80,
            activeColor: color,
            label: '${(value * 100).toStringAsFixed(0)}%',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
