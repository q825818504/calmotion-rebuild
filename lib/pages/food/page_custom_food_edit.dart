import 'package:flutter/material.dart';

import '../../bean/food.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/food_db.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 自定义食物 —— 新建 / 编辑
///
/// 对应原工程 `pages/food/page_custom_food_edit.dart`。
/// 营养值统一按「每 100g」录入，与内置食物库同一口径，
/// 这样份量折算（`FoodDb.unitGramOf` / `calorieOf`）可直接复用。
class CustomFoodEditPage extends StatefulWidget {
  const CustomFoodEditPage({super.key, this.food});

  /// 传入则为编辑，为空则新建
  final Food? food;

  @override
  State<CustomFoodEditPage> createState() => _CustomFoodEditPageState();
}

class _CustomFoodEditPageState extends State<CustomFoodEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _unit;
  late final TextEditingController _unitGram;
  late final TextEditingController _calorie;
  late final TextEditingController _carb;
  late final TextEditingController _protein;
  late final TextEditingController _fat;
  late final TextEditingController _fiber;
  late final TextEditingController _sodium;
  late final TextEditingController _calcium;
  late final TextEditingController _iron;
  late final TextEditingController _cholesterol;

  String _category = '主食';
  bool _busy = false;

  static const List<String> _cats = <String>[
    '主食',
    '肉类',
    '水产',
    '蛋奶',
    '豆制品',
    '蔬菜',
    '水果',
    '坚果',
    '饮料',
    '菜品',
    '快餐',
    '零食',
    '其他',
  ];

  @override
  void initState() {
    super.initState();
    final Food? f = widget.food;
    _name = TextEditingController(text: f?.foodName ?? '');
    _unit = TextEditingController(text: f?.unit ?? '份');
    _unitGram = TextEditingController(
        text: (f == null || f.unitGram <= 0) ? '100' : _n(f.unitGram));
    _calorie = TextEditingController(text: f == null ? '' : _n(f.calorie));
    _carb = TextEditingController(text: f == null ? '' : _n(f.carbohydrate));
    _protein = TextEditingController(text: f == null ? '' : _n(f.protein));
    _fat = TextEditingController(text: f == null ? '' : _n(f.fat));
    _fiber = TextEditingController(text: f == null ? '' : _n(f.fiber));
    _sodium = TextEditingController(text: f == null ? '' : _n(f.sodium));
    _calcium = TextEditingController(text: f == null ? '' : _n(f.calcium));
    _iron = TextEditingController(text: f == null ? '' : _n(f.iron));
    _cholesterol = TextEditingController(
        text: f == null ? '' : _n(f.cholesterol));
    if (f != null) {
      final String c = FoodDb.I.categoryOf(f);
      if (_cats.contains(c)) _category = c;
    }
  }

  static String _n(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(1);
  }

  double _v(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _name, _unit, _unitGram, _calorie, _carb, _protein, _fat,
      _fiber, _sodium, _calcium, _iron, _cholesterol,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      _toast('请填写食物名称', error: true);
      return;
    }
    final double unitGram = _v(_unitGram);
    if (unitGram <= 0) {
      _toast('单位克重需大于 0（如「1 碗 = 150g」填 150）', error: true);
      return;
    }
    if (widget.food == null && FoodDb.I.all.any(
        (Food f) => f.foodName.trim() == name)) {
      _toast('已有同名食物，建议改名或直接编辑已有的', error: true);
      return;
    }
    setState(() => _busy = true);
    final Food f = Food(
      foodId: widget.food?.foodId ?? 0,
      foodName: name,
      foodType: _cats.indexOf(_category),
      calorie: _v(_calorie),
      carbohydrate: _v(_carb),
      protein: _v(_protein),
      fat: _v(_fat),
      fiber: _v(_fiber),
      sodium: _v(_sodium),
      calcium: _v(_calcium),
      iron: _v(_iron),
      cholesterol: _v(_cholesterol),
      isCustom: true,
      unit: _unit.text.trim().isEmpty ? '份' : _unit.text.trim(),
      unitGram: unitGram,
    );
    await LocalRepository.I.saveCustomFood(f);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast('已保存');
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final Food? f = widget.food;
    if (f == null) return;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除自定义食物'),
        content: Text('确认删除「${f.foodName}」吗？'),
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
    await LocalRepository.I.removeCustomFood(f.foodId);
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
    final bool isEdit = widget.food != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? '编辑食物' : '新建食物'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          if (isEdit)
            IconButton(
              tooltip: '删除',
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
                _field('名称', _name, '如：自制鸡胸沙拉'),
                const SizedBox(height: 12),
                Text('分类', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final String c in _cats)
                      GestureDetector(
                        onTap: () => setState(() => _category = c),
                        behavior: HitTestBehavior.opaque,
                        child: PillTag(
                          text: c,
                          color: _category == c
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _field('单位名称', _unit, '碗 / 个 / 片 / 份'),
                const SizedBox(height: 12),
                _field('1 单位 = 多少克', _unitGram, '150',
                    keyboard: TextInputType.number),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SectionTitle(title: '每 100g 营养'),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('按食品包装上的「每 100g」数值填写，不确定的可留空（记 0）',
                style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
          ),
          AppCard(
            child: Column(
              children: <Widget>[
                _field('热量 (kcal)', _calorie, '116',
                    keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('碳水 (g)', _carb, '25.9', keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('蛋白质 (g)', _protein, '2.6',
                    keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('脂肪 (g)', _fat, '0.3', keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('膳食纤维 (g)', _fiber, '0.3',
                    keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('钠 (mg)', _sodium, '2', keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('钙 (mg)', _calcium, '7', keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('铁 (mg)', _iron, '0.2', keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field('胆固醇 (mg)', _cholesterol, '0',
                    keyboard: TextInputType.number),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GreenButton(text: _busy ? '保存中…' : '保存', onTap: _busy ? null : _save),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.tips_and_updates_outlined,
                    size: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '自定义食物保存在本机（local.food.custom），'
                    '会出现在食物列表与搜索里，可以按份量正常记录。\n'
                    '营养值只影响估算，不做医学建议。',
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c,
    String hint, {
    TextInputType? keyboard,
  }) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 104,
          child: Text(label,
              style: AppTextStyle.caption.copyWith(fontSize: 11.5)),
        ),
        Expanded(
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F5),
              borderRadius: BorderRadius.circular(9),
            ),
            child: TextField(
              controller: c,
              keyboardType: keyboard,
              style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle:
                    AppTextStyle.caption.copyWith(fontSize: 11, color: AppColors.textHint),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
