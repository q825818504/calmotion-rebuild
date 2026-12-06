import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/food.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../view_model/hot_model.dart';
import '../../widget/app_card.dart';
import 'page_food_deatil.dart';

/// 食物搜索 / 列表 —— 对应原工程 `lib/pages/food/page_food_list.dart`
/// + `food_search_pop.dart` + `page_food_rank.dart`。
///
/// 接口：`searchFood` / `searchFoodFast` / `getRecentlyFoodList` /
///      `getCollectFoodList` / `getCusFoodList` / `getFoodListByTag`
///
/// 注：原工程把「详情」拼作 `page_food_deatil.dart`（deatil），此处保留原拼写。
class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key, this.period = 1});

  /// 记录到哪个时段：1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐
  final int period;

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _focus = FocusNode();

  int _tab = 0;
  String _query = '';

  static const List<String> _tabs = <String>['最近', '收藏', '自定义'];

  /// 占位数据（真实场景由 searchFood 返回）
  static const List<Food> _mock = <Food>[
    Food(foodId: 1, foodName: '燕麦牛奶', calorie: 210, carbohydrate: 32, protein: 9, fat: 6, unit: '碗'),
    Food(foodId: 2, foodName: '鸡胸肉沙拉', calorie: 285, carbohydrate: 12, protein: 34, fat: 11, unit: '份'),
    Food(foodId: 3, foodName: '杂粮饭', calorie: 232, carbohydrate: 48, protein: 6, fat: 2, unit: '碗'),
    Food(foodId: 4, foodName: '水煮蛋', calorie: 78, carbohydrate: 1, protein: 6, fat: 5, unit: '个'),
    Food(foodId: 5, foodName: '全麦面包', calorie: 138, carbohydrate: 25, protein: 5, fat: 2, unit: '片'),
    Food(foodId: 6, foodName: '无糖酸奶', calorie: 96, carbohydrate: 8, protein: 5, fat: 4, unit: '杯'),
    Food(foodId: 7, foodName: '清蒸鲈鱼', calorie: 176, carbohydrate: 0, protein: 30, fat: 6, unit: '份'),
    Food(foodId: 8, foodName: '西兰花', calorie: 42, carbohydrate: 7, protein: 3, fat: 0.4, unit: '份'),
    Food(foodId: 9, foodName: '拿铁咖啡', calorie: 132, carbohydrate: 11, protein: 6, fat: 7, unit: '杯'),
    Food(foodId: 10, foodName: '牛油果', calorie: 160, carbohydrate: 8, protein: 2, fat: 15, unit: '个'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Food> get _filtered {
    if (_query.trim().isEmpty) return _mock;
    final String q = _query.trim().toLowerCase();
    return _mock
        .where((Food f) =>
            f.foodName.toLowerCase().contains(q) ||
            f.brand.toLowerCase().contains(q))
        .toList();
  }

  String get _periodName => switch (widget.period) {
        1 => '早餐',
        2 => '午餐',
        3 => '晚餐',
        _ => '加餐',
      };

  Future<void> _add(Food f) async {
    await context.read<HotModel>().addFoodRecord(
          foodId: f.foodId,
          foodName: f.foodName,
          heft: 1,
          heftUnit: f.unit.isEmpty ? '份' : f.unit,
          period: widget.period,
          calorie: f.calorie,
          carbohydrate: f.carbohydrate,
          protein: f.protein,
          fat: f.fat,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('已添加到$_periodName：${f.foodName}'),
        duration: const Duration(seconds: 2),
      ));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final List<Food> list = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('添加$_periodName'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FoodCustomHintPage(),
              ),
            ),
            child: const Text('自定义'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // 搜索 + 三 tab
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Column(
              children: <Widget>[
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.search,
                          size: 17, color: AppColors.textHint),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _search,
                          focusNode: _focus,
                          style: AppTextStyle.bodyMedium,
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: '搜索食物名称 / 品牌',
                            hintStyle: AppTextStyle.bodyMedium
                                .copyWith(color: AppColors.textHint),
                          ),
                          onChanged: (String v) => setState(() => _query = v),
                        ),
                      ),
                      if (_query.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          child: const Icon(Icons.close,
                              size: 15, color: AppColors.textHint),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: List<Widget>.generate(_tabs.length, (int i) {
                    final bool active = i == _tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.primaryWash,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _tabs[i],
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
              ],
            ),
          ),

          // 列表
          Expanded(
            child: list.isEmpty
                ? const EmptyView(
                    asset: 'assets/images/3.0x/food_empty.png',
                    text: '没有找到相关食物，换个关键词试试',
                    height: 260,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    physics: const BouncingScrollPhysics(),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext c, int i) =>
                        _FoodRow(food: list[i], onAdd: () => _add(list[i])),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.food, required this.onAdd});

  final Food food;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FoodDetailPage(food: food),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              food.foodName.characters.first,
              style: AppTextStyle.titleMedium.copyWith(
                color: AppColors.primaryDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  food.foodName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodyLarge,
                ),
                const SizedBox(height: 3),
                Text(
                  '每 100g · ${food.calorie.toStringAsFixed(0)} kcal',
                  style: AppTextStyle.caption,
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    _macro('碳', food.carbohydrate, AppColors.carb),
                    const SizedBox(width: 8),
                    _macro('蛋', food.protein, AppColors.protein),
                    const SizedBox(width: 8),
                    _macro('脂', food.fat, AppColors.fat),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAdd,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.add, size: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _macro(String label, double v, Color c) => Text(
        '$label${v.toStringAsFixed(v >= 10 ? 0 : 1)}g',
        style: AppTextStyle.caption.copyWith(fontSize: 9, color: c),
      );
}

/// 自定义食物入口占位（对应原工程 `page_custom_food_edit.dart` 的入口）
class FoodCustomHintPage extends StatelessWidget {
  const FoodCustomHintPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('自定义食物'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            const AppCard(
              color: AppColors.primaryWash,
              child: Text(
                '自定义食物只对你自己可见，可以随时编辑或删除。'
                '删除自定义食物不会影响已添加的饮食记录，但您将无法再查看该食物的详情信息。',
                style: TextStyle(
                  fontFamily: AppTextStyle.fontPrimary,
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            EmptyView(
              asset: 'assets/images/3.0x/me_custom_food.png',
              text: '还没有自定义食物',
              height: 220,
            ),
            const Spacer(),
            GreenButton(
              text: '创建自定义食物',
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(
                    content: Text('自定义食物编辑页开发中'),
                  ));
              },
            ),
          ],
        ),
      ),
    );
  }
}
