import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/food.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/food_db.dart';
import '../../view_model/hot_model.dart';
import '../../widget/app_card.dart';
import 'page_food_deatil.dart';
import '../../local/local_repository.dart';
import 'page_food_custom_manager.dart';

/// 食物搜索 / 列表 —— 对应原工程 `lib/pages/food/page_food_list.dart`
/// + `food_search_pop.dart` + `page_food_rank.dart`。
///
/// 本地无限制版：数据来自内置 `assets/data/food_db.json`（154 条常见食物），
/// 不再调用 `searchFood` / `getRecentlyFoodList` 等接口。
///
/// 注：原工程把「详情」拼作 `page_food_deatil.dart`（deatil），此处保留原拼写。
class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key, this.period = 1, this.onlyCollected = false});

  /// 记录到哪个时段：1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐
  final int period;

  /// 只显示收藏（从「我的 - 收藏」进入）
  final bool onlyCollected;

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _focus = FocusNode();

  String _query = '';
  String _category = '全部';
  bool _ready = false;

  List<String> _categories = const <String>['全部'];

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  Future<void> _load() async {
    await FoodDb.I.load();
    if (!mounted) return;
    setState(() {
      _ready = true;
      _categories = <String>['全部', '收藏', ...FoodDb.I.categories];
      if (widget.onlyCollected) _category = '收藏';
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Food> get _list {
    if (_category == '收藏') {
      final List<int> ids = LocalRepository.I.collectedFoodIds();
      return ids.map(FoodDb.I.byId).whereType<Food>().toList();
    }
    return _searchResult;
  }

  List<Food> get _searchResult =>
      FoodDb.I.search(_query, category: _category, limit: 120);

  String get _periodName => switch (widget.period) {
        1 => '早餐',
        2 => '午餐',
        3 => '晚餐',
        _ => '加餐',
      };

  /// 快速添加：按 100g 一份记入
  Future<void> _quickAdd(Food f) async {
    // 按食物自身单位克重折算，与详情页口径一致
    final double gram = FoodDb.unitGramOf(f);
    final double factor = gram / 100.0;
    await context.read<HotModel>().addFoodRecord(
          foodId: f.foodId,
          foodName: f.foodName,
          heft: 1,
          heftUnit: f.unit.isEmpty ? '份' : f.unit,
          period: widget.period,
          calorie: f.calorie * factor,
          carbohydrate: f.carbohydrate * factor,
          protein: f.protein * factor,
          fat: f.fat * factor,
          fiber: f.fiber * factor,
          sodium: f.sodium * factor,
          calcium: f.calcium * factor,
          iron: f.iron * factor,
          cholesterol: f.cholesterol * factor,
          gram: gram,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            '已添加到$_periodName：${f.foodName}（1${f.unit.isEmpty ? '份' : f.unit} ≈ ${FoodDb.unitGramOf(f).toStringAsFixed(0)}g）'),
        duration: const Duration(seconds: 2),
      ));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final List<Food> list = _ready ? _list : const <Food>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('添加$_periodName'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FoodCustomManagerPage(),
                ),
              );
              if (!mounted) return;
              await FoodDb.I.load();
              setState(() {});
            },
            child: const Text('自定义'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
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
                            hintText: '搜索食物（共 ${FoodDb.I.count} 条本地数据）',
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
                const SizedBox(height: 8),
                SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 7),
                    itemBuilder: (BuildContext c, int i) {
                      final String cat = _categories[i];
                      final bool active = cat == _category;
                      return GestureDetector(
                        onTap: () => setState(() => _category = cat),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.primaryWash,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            cat,
                            style: AppTextStyle.caption.copyWith(
                              fontSize: 11.5,
                              color:
                                  active ? Colors.white : AppColors.primaryDeep,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: !_ready
                ? const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : list.isEmpty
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
                        itemBuilder: (BuildContext c, int i) => _FoodRow(
                          collected:
                              LocalRepository.I.isFoodCollected(list[i].foodId),
                          onToggleCollect: () async {
                            final bool now = await LocalRepository.I
                                .toggleFoodCollect(list[i].foodId);
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(
                                content: Text(
                                    now ? '已收藏「${list[i].foodName}」' : '已取消收藏'),
                                duration: const Duration(seconds: 1),
                              ));
                          },
                          food: list[i],
                          category: FoodDb.I.categoryOf(list[i]),
                          onAdd: () => _quickAdd(list[i]),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FoodDetailPage(
                                food: list[i],
                                period: widget.period,
                              ),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({
    required this.collected,
    required this.onToggleCollect,
    required this.food,
    required this.category,
    required this.onAdd,
    required this.onTap,
  });

  final Food food;
  final String category;
  final VoidCallback onAdd;
  final VoidCallback onTap;
  final bool collected;
  final VoidCallback onToggleCollect;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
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
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        food.foodName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.bodyLarge,
                      ),
                    ),
                    const SizedBox(width: 5),
                    PillTag(text: category, color: AppColors.primary),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '1${food.unit.isEmpty ? '份' : food.unit} ≈ '
                  '${FoodDb.unitGramOf(food).toStringAsFixed(0)}g · '
                  '${FoodDb.unitCalorie(food).toStringAsFixed(0)} kcal'
                  '（每100g ${food.calorie.toStringAsFixed(0)} kcal）',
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
            onTap: onToggleCollect,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(right: 6, top: 4, bottom: 4),
              child: Icon(
                collected ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 20,
                color: collected ? AppColors.vipGold : AppColors.textHint,
              ),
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
              child: const Icon(Icons.add, size: 18, color: Colors.white),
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
                '自定义食物只存在本机，可以随时编辑或删除。'
                '删除自定义食物不会影响已添加的饮食记录。',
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
