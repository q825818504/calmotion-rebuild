import 'package:calmotion/local/food_db.dart';
import 'package:calmotion/local/local_store.dart';
import 'package:calmotion/pages/recipe/FragRecipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 推荐食谱的生成逻辑（原来这里是 6 条写死的示例数据）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // FoodDb.all = 内置 + 自定义，后者要走 LocalStore
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStore.init();
    await FoodDb.I.load();
  });

  group('buildRecommended', () {
    test('返回 5 套模板', () {
      final List<RecipeSpec> list = buildRecommended(1650);
      expect(list.length, 5);
      // 标签不重复
      final Set<String> tags = list.map((RecipeSpec e) => e.tag).toSet();
      expect(tags.length, 5);
    });

    test('每套都有条目且热量为正', () {
      for (final RecipeSpec sp in buildRecommended(1650)) {
        expect(sp.items.isNotEmpty, isTrue, reason: '${sp.title} 应有条目');
        expect(sp.calorie, greaterThan(0), reason: '${sp.title} 热量应 > 0');
      }
    });

    test('热量随预算缩放：1800 的总额大于 1200', () {
      double total(List<RecipeSpec> l) =>
          l.fold<double>(0, (double a, RecipeSpec b) => a + b.calorie);
      final double low = total(buildRecommended(1200));
      final double high = total(buildRecommended(1800));
      expect(high, greaterThan(low));
    });

    test('预算为 0 时用 1650 兜底，不出现 0 热量', () {
      final List<RecipeSpec> list = buildRecommended(0);
      expect(list.length, 5);
      for (final RecipeSpec sp in list) {
        expect(sp.calorie, greaterThan(100));
      }
    });

    test('三宏之和与总热量大致吻合（换算系数校验）', () {
      // 碳水/蛋白 4 kcal/g，脂肪 9 kcal/g
      for (final RecipeSpec sp in buildRecommended(1650)) {
        final double kcalFromMacros =
            sp.carb * 4 + sp.protein * 4 + sp.fat * 9;
        // 食物库的营养值与热量本身就不是严格 4/4/9（含纤维、酒精等），
        // 允许 25% 偏差
        expect(
          (kcalFromMacros - sp.calorie).abs() / sp.calorie,
          lessThan(0.25),
          reason: '${sp.title}: 宏量 ${kcalFromMacros.toStringAsFixed(0)} vs '
              '热量 ${sp.calorie.toStringAsFixed(0)}',
        );
      }
    });

    test('条目都带克数与餐次', () {
      for (final RecipeSpec sp in buildRecommended(1650)) {
        for (final dynamic it in sp.items) {
          expect(it.gram as double, greaterThan(0));
          expect(<int>[1, 2, 3, 4].contains(it.meal as int), isTrue);
        }
      }
    });

    test('搜索可按食材名匹配', () {
      final List<RecipeSpec> list = buildRecommended(1650);
      final List<RecipeSpec> hit = list
          .where((RecipeSpec e) =>
              e.items.any((dynamic it) => (it.name as String).contains('鸡胸')))
          .toList();
      expect(hit.isNotEmpty, isTrue);
    });
  });
}
