import 'package:flutter/material.dart';

import '../../bean/food.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/food_db.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';
import 'page_custom_food_edit.dart';

/// 自定义食物管理 —— 对应原工程 `pages/food/page_food_custom_manager.dart`
class FoodCustomManagerPage extends StatefulWidget {
  const FoodCustomManagerPage({super.key});

  @override
  State<FoodCustomManagerPage> createState() => _FoodCustomManagerPageState();
}

class _FoodCustomManagerPageState extends State<FoodCustomManagerPage> {
  List<Food> _list = const <Food>[];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _list = FoodDb.I.custom;
    if (mounted) setState(() {});
  }

  Future<void> _openEdit([Food? f]) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => CustomFoodEditPage(food: f)),
    );
    if (changed == true) _reload();
  }

  Future<void> _delete(Food f) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除'),
        content: Text('确认删除「${f.foodName}」吗？已记录的饮食不受影响。'),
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
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('自定义食物'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            tooltip: '新建',
            onPressed: () => _openEdit(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _list.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: <Widget>[
                const EmptyView(
                  asset: 'assets/images/3.0x/food_empty.png',
                  text: '还没有自定义食物',
                  height: 220,
                ),
                const SizedBox(height: 6),
                GreenButton(text: '新建食物', onTap: () => _openEdit()),
                const SizedBox(height: 14),
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(Icons.info_outline,
                          size: 15, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '内置食物库有 154 条常见食物，找不到的（比如常吃的外卖、'
                          '自制菜品）可以在这里按包装营养表自己建一条，'
                          '之后就能按份量正常记录。',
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
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              itemCount: _list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext c, int i) {
                final Food f = _list[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  onTap: () => _openEdit(f),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(f.foodName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.titleSmall),
                                ),
                                const SizedBox(width: 6),
                                PillTag(
                                  text: FoodDb.I.categoryOf(f),
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '每100g ${f.calorie.toStringAsFixed(0)} kcal · '
                              '碳${f.carbohydrate.toStringAsFixed(0)} '
                              '蛋${f.protein.toStringAsFixed(0)} '
                              '脂${f.fat.toStringAsFixed(0)} · '
                              '1${f.unit} ≈ ${f.unitGram.toStringAsFixed(0)}g',
                              style: AppTextStyle.caption.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 18,
                        onPressed: () => _delete(f),
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.textHint),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
