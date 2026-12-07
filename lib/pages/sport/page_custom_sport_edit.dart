import 'package:flutter/material.dart';

import '../../bean/sport.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 自定义运动 —— 对应原工程 `pages/sport/page_custom_sport_edit.dart`
///
/// 运动的热量估算用 `kcal = MET × 体重(kg) × 小时`，
/// 所以自定义运动只需要一个 **MET 值**。这里把 `Sport.calorie` 字段当作 MET 存
/// （内置运动库里 Met 也是这么用的）。
class CustomSportEditPage extends StatefulWidget {
  const CustomSportEditPage({super.key, this.sport});

  final Sport? sport;

  @override
  State<CustomSportEditPage> createState() => _CustomSportEditPageState();
}

class _CustomSportEditPageState extends State<CustomSportEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _met;

  String _label = '有氧';
  bool _busy = false;

  static const List<String> _labels = <String>['有氧', '力量', '柔韧', '其他'];

  /// 常见强度参考，帮用户估算 MET
  static const List<(String, double)> _refs = <(String, double)>[
    ('散步 / 拉伸', 2.5),
    ('家务 / 慢走', 3.5),
    ('快走 / 广场舞', 4.3),
    ('瑜伽 / 太极', 2.5),
    ('力量训练（一般）', 5.0),
    ('游泳（休闲）', 6.0),
    ('骑行（休闲）', 6.8),
    ('慢跑', 7.0),
    ('跳绳 / 高强度间歇', 11.0),
  ];

  @override
  void initState() {
    super.initState();
    final Sport? s = widget.sport;
    _name = TextEditingController(text: s?.sportName ?? '');
    _met = TextEditingController(
        text: (s == null || s.calorie <= 0) ? '5.0' : s.calorie.toStringAsFixed(1));
    if (s != null && _labels.contains(s.sportLabels)) _label = s.sportLabels;
  }

  @override
  void dispose() {
    _name.dispose();
    _met.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      _toast('请填写运动名称', error: true);
      return;
    }
    final double met = double.tryParse(_met.text.trim()) ?? 0;
    if (met <= 0.5 || met > 20) {
      _toast('MET 值应在 0.5 ~ 20 之间', error: true);
      return;
    }
    if (widget.sport == null &&
        LocalRepository.I.customSports().any(
            (Sport s) => s.sportName.trim() == name)) {
      _toast('已有同名自定义运动', error: true);
      return;
    }
    setState(() => _busy = true);
    await LocalRepository.I.saveCustomSport(Sport(
      sportId: widget.sport?.sportId ?? 0,
      sportName: name,
      calorie: met,
      sportUnit: '分钟',
      isCustom: true,
      sportLabels: _label,
    ));
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final Sport? s = widget.sport;
    if (s == null) return;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除自定义运动'),
        content: Text('确认删除「${s.sportName}」吗？已记录的运动不受影响。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalRepository.I.removeCustomSport(s.sportId);
    if (!mounted) return;
    Navigator.of(context).pop(true);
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
    final bool isEdit = widget.sport != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? '编辑运动' : '新建运动'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          if (isEdit)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
            ),
          TextButton(
            onPressed: _busy ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          const SectionTitle(title: '基本信息'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('名称', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F5),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: TextField(
                    controller: _name,
                    style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: '如：爬山、跳绳（双摇）',
                      hintStyle: AppTextStyle.caption
                          .copyWith(fontSize: 11, color: AppColors.textHint),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('分类', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final String l in _labels)
                      GestureDetector(
                        onTap: () => setState(() => _label = l),
                        behavior: HitTestBehavior.opaque,
                        child: PillTag(
                          text: l,
                          color: _label == l
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('MET 值（代谢当量）', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F5),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: TextField(
                    controller: _met,
                    keyboardType: TextInputType.number,
                    style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: '5.0',
                      suffixText: 'MET',
                      suffixStyle: AppTextStyle.caption.copyWith(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SectionTitle(title: 'MET 参考'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: <Widget>[
                for (final (String, double) e in _refs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(e.$1,
                              style: AppTextStyle.caption
                                  .copyWith(fontSize: 11.5)),
                        ),
                        Text('${e.$2}',
                            style: AppTextStyle.caption.copyWith(
                                fontSize: 11,
                                color: AppColors.primaryDeep,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => setState(
                              () => _met.text = e.$2.toStringAsFixed(1)),
                          behavior: HitTestBehavior.opaque,
                          child: const Icon(Icons.north_west,
                              size: 12, color: AppColors.textHint),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.calculate_outlined,
                    size: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '热量估算：MET × 体重(kg) × 小时。\n'
                    '举例：60kg 的人做 MET 5.0 的运动 30 分钟 ≈ 5.0 × 60 × 0.5 = 150 kcal。\n'
                    '数值越接近日常感受，估算越准；不确定时选一个相近的参考值即可。',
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
          GreenButton(text: _busy ? '保存中…' : '保存', onTap: _busy ? null : _save),
        ],
      ),
    );
  }
}
