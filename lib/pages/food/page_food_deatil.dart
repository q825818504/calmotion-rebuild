import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/food.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/food_db.dart';
import '../../view_model/hot_model.dart';
import '../../widget/app_card.dart';
import '../../widget/calorie_ring.dart';

/// 食物详情 —— 对应原工程 `lib/pages/food/page_food_deatil.dart`
/// + `food_detail_view.dart` + `other_nutrition_view.dart` + `food_score_view.dart`
/// + `page_add_heft.dart`（份量选择）。
///
/// 注：原工程把 `detail` 拼作 `deatil`，此处保留原拼写以维持结构一致。
class FoodDetailPage extends StatefulWidget {
  const FoodDetailPage({
    super.key,
    required this.food,
    this.period = 1,
    this.autoPop = true,
  });

  final Food food;
  final int period;

  /// 添加成功后是否自动返回
  final bool autoPop;

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  /// 份量（默认 1 份）
  double _heft = 1;

  /// 单位：份 / 克
  int _unitIndex = 0;

  static const List<String> _units = <String>['份', '克'];

  /// 一个单位的克重（来自食物库，缺省 100g）
  double get _unitGram => FoodDb.unitGramOf(widget.food);

  /// 当前实际克重
  double get _gram => _unitIndex == 0 ? _heft * _unitGram : _heft;

  /// 相对「每 100g」的倍数，热量与三宏统一按它缩放
  double get _factor => _gram / 100.0;

  double get _calorie => widget.food.calorie * _factor;

  String get _periodName => switch (widget.period) {
        1 => '早餐',
        2 => '午餐',
        3 => '晚餐',
        _ => '加餐',
      };

  Future<void> _add() async {
    await context.read<HotModel>().addFoodRecord(
          foodId: widget.food.foodId,
          foodName: widget.food.foodName,
          heft: _factor,
          heftUnit: widget.food.unit.isEmpty ? '份' : widget.food.unit,
          period: widget.period,
          calorie: widget.food.calorie * _factor,
          carbohydrate: widget.food.carbohydrate * _factor,
          protein: widget.food.protein * _factor,
          fat: widget.food.fat * _factor,
          fiber: widget.food.fiber * _factor,
          sodium: widget.food.sodium * _factor,
          calcium: widget.food.calcium * _factor,
          iron: widget.food.iron * _factor,
          cholesterol: widget.food.cholesterol * _factor,
          gram: _gram,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('已添加到$_periodName：${widget.food.foodName}'),
        duration: const Duration(seconds: 2),
      ));
    if (widget.autoPop) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final Food f = widget.food;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('食物详情'),
        actions: <Widget>[
          IconButton(
            tooltip: '提交纠错',
            icon: const Icon(Icons.flag_outlined, size: 19),
            onPressed: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(
                content: Text('食物数据准确性：如遇微量元素数据不准确，'
                    '请在右上角提交纠错并描述清晰。'),
                duration: Duration(seconds: 3),
              )),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 100),
        children: <Widget>[
          // 头部：名称 + 品牌 + 热量
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primaryWash,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        f.foodName.characters.first,
                        style: AppTextStyle.titleLarge.copyWith(
                          color: AppColors.primaryDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(f.foodName, style: AppTextStyle.titleMedium),
                          const SizedBox(height: 3),
                          Text(
                            f.brand.isEmpty ? '每 100g 营养' : f.brand,
                            style: AppTextStyle.caption,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          _calorie.toStringAsFixed(0),
                          style: AppTextStyle.numberBig.copyWith(
                            color: AppColors.primaryDeep,
                            fontSize: 28,
                          ),
                        ),
                        Text('kcal', style: AppTextStyle.caption),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    MacroRing(
                      value: (f.carbohydrate / 60).clamp(0, 1).toDouble(),
                      color: AppColors.carb,
                      label: '碳水',
                      amount: f.carbohydrate * _factor,
                      plan: 60,
                      size: 58,
                    ),
                    MacroRing(
                      value: (f.protein / 30).clamp(0, 1).toDouble(),
                      color: AppColors.protein,
                      label: '蛋白质',
                      amount: f.protein * _factor,
                      plan: 30,
                      size: 58,
                    ),
                    MacroRing(
                      value: (f.fat / 20).clamp(0, 1).toDouble(),
                      color: AppColors.fat,
                      label: '脂肪',
                      amount: f.fat * _factor,
                      plan: 20,
                      size: 58,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 微量元素
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '其他营养',
                  icon: Icons.science_outlined,
                ),
                const SizedBox(height: 12),
                NutritionBar(
                  label: '膳食纤维',
                  value: f.fiber * _factor,
                  plan: 25,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                NutritionBar(
                  label: '钠',
                  value: f.sodium * _factor,
                  plan: 2000,
                  color: AppColors.info,
                  unit: 'mg',
                ),
                const SizedBox(height: 8),
                NutritionBar(
                  label: '胆固醇',
                  value: f.cholesterol * _factor,
                  plan: 300,
                  color: AppColors.fat,
                  unit: 'mg',
                ),
                const SizedBox(height: 8),
                NutritionBar(
                  label: '钙',
                  value: f.calcium * _factor,
                  plan: 800,
                  color: AppColors.protein,
                  unit: 'mg',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 份量选择
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '记录份量',
                  icon: Icons.scale_outlined,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        children: List<Widget>.generate(_units.length, (int i) {
                          final bool active = i == _unitIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _unitIndex = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.primaryWash,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _units[i],
                                  style: AppTextStyle.label.copyWith(
                                    color: active
                                        ? Colors.white
                                        : AppColors.primaryDeep,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    _StepButton(
                      icon: Icons.remove,
                      onTap: () => setState(() {
                        _heft = (_heft - (_unitIndex == 0 ? 0.5 : 10))
                            .clamp(_unitIndex == 0 ? 0.5 : 10.0, 2000)
                            .toDouble();
                      }),
                    ),
                    Container(
                      width: 66,
                      alignment: Alignment.center,
                      child: Text(
                        _unitIndex == 0
                            ? '${_heft.toStringAsFixed(_heft % 1 == 0 ? 0 : 1)}'
                            : '${_heft.toStringAsFixed(0)}g',
                        style: AppTextStyle.numberSmall.copyWith(fontSize: 17),
                      ),
                    ),
                    _StepButton(
                      icon: Icons.add,
                      onTap: () => setState(() {
                        _heft = (_heft + (_unitIndex == 0 ? 0.5 : 10))
                            .clamp(0.5, 999)
                            .toDouble();
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '约 ${_gram.toStringAsFixed(0)}g · ${_calorie.toStringAsFixed(0)} kcal',
                  style: AppTextStyle.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 免责
          const AppCard(
            color: AppColors.primaryWash,
            child: Text(
              '免责声明：营养标准和建议基于健康成年人一般膳食参考值，'
              '仅供健康管理参考，不作为医疗诊断或治疗依据。',
              style: TextStyle(
                fontFamily: AppTextStyle.fontPrimary,
                fontSize: 11,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: GreenButton(
            text: '添加到$_periodName · ${_calorie.toStringAsFixed(0)} kcal',
            onTap: _add,
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primaryWash,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primaryDeep),
      ),
    );
  }
}
