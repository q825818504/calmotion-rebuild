import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../bean/food.dart';
import 'json_safe.dart';
import 'local_repository.dart';

/// 本地食物库 —— 离线版的"食物数据源"。
///
/// 原应用从服务端 `searchFood` / `getFoodListByTag` 拉取 70 万条食物；
/// 本地版内置一份 154 条的常见食物参考库（`assets/data/food_db.json`），
/// 覆盖主食/肉类/水产/蛋奶/豆制品/蔬菜/水果/坚果/饮料/菜品/快餐/零食。
///
/// 数据为每 100g 可食部的公开营养参考值，用于离线估算。
class FoodDb {
  FoodDb._();

  static final FoodDb I = FoodDb._();

  final List<Food> _all = <Food>[];
  bool _loaded = false;

  bool get loaded => _loaded;
  int get count => _all.length;

  /// 分类（按 JSON 出现顺序去重）
  final List<String> _categories = <String>[];
  List<String> get categories => List<String>.unmodifiable(_categories);

  /// 内置 + 自定义
  List<Food> get all => <Food>[..._all, ...LocalRepository.I.customFoods()];

  /// 自定义食物（供管理页使用）
  List<Food> get custom => LocalRepository.I.customFoods();

  Future<void> load() async {
    if (_loaded) return;
    try {
      final String raw =
          await rootBundle.loadString('assets/data/food_db.json');
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final dynamic e in decoded) {
          if (e is! Map<String, dynamic>) continue;
          final Food f = Food(
            foodId: e.intOf('id'),
            foodName: e.strOf('name'),
            calorie: e.doubleOf('kcal'),
            carbohydrate: e.doubleOf('carb'),
            protein: e.doubleOf('protein'),
            fat: e.doubleOf('fat'),
            fiber: e.doubleOf('fiber'),
            sodium: e.doubleOf('sodium'),
            unit: e.strOf('unit', '份'),
            unitGram: e.doubleOf('gram', 100),
            foodType: _categoryIndex(e.strOf('category')),
          );
          _all.add(f);
          final String c = e.strOf('category');
          if (c.isNotEmpty && !_categories.contains(c)) _categories.add(c);
        }
      }
    } catch (_) {
      // 资源缺失时保持空库，页面显示空态而不是崩溃
    }
    _loaded = true;
  }

  int _categoryIndex(String c) {
    const List<String> known = <String>[
      '主食',
      '肉类',
      '水产',
      '蛋奶',
      '豆制品',
      '蔬菜',
      '水果',
      '坚果',
      '油脂',
      '饮料',
      '菜品',
      '快餐',
      '零食',
      '加工',
    ];
    final int i = known.indexOf(c);
    return i < 0 ? 0 : i;
  }

  String categoryOf(Food f) {
    const List<String> known = <String>[
      '主食',
      '肉类',
      '水产',
      '蛋奶',
      '豆制品',
      '蔬菜',
      '水果',
      '坚果',
      '油脂',
      '饮料',
      '菜品',
      '快餐',
      '零食',
      '加工',
    ];
    if (f.foodType >= 0 && f.foodType < known.length) return known[f.foodType];
    return '其他';
  }

  /// 按分类取
  List<Food> byCategory(String category) {
    final List<Food> pool = all;
    if (category == '全部' || category.isEmpty) return pool;
    return pool.where((Food f) => categoryOf(f) == category).toList();
  }

  /// 搜索：名称包含（忽略大小写），支持按分类过滤
  List<Food> search(
    String query, {
    String category = '全部',
    int limit = 60,
  }) {
    final String q = query.trim().toLowerCase();
    Iterable<Food> src = all;
    if (category != '全部' && category.isNotEmpty) {
      src = src.where((Food f) => categoryOf(f) == category);
    }
    if (q.isNotEmpty) {
      src = src.where((Food f) => f.foodName.toLowerCase().contains(q));
    }
    return src.take(limit).toList();
  }

  /// 一个单位的克重（缺省 100g）
  static double unitGramOf(Food f) => f.unitGram > 0 ? f.unitGram : 100;

  /// 一份（1 个 unit）的热量
  static double unitCalorie(Food f) => f.calorie * unitGramOf(f) / 100.0;

  /// [heft] 份的热量
  static double calorieOf(Food f, double heft) => unitCalorie(f) * heft;

  /// 按 id 取
  Food? byId(int id) {
    for (final Food f in all) {
      if (f.foodId == id) return f;
    }
    return null;
  }

  /// 今日推荐：随机取 N 条（避免每次打开都一样）
  List<Food> recommend({int n = 8, int seed = 0}) {
    if (_all.isEmpty) return <Food>[];
    final int start = (seed + DateTime.now().day * 7) % _all.length;
    return List<Food>.generate(
      n,
      (int i) => _all[(start + i * 11) % _all.length],
    );
  }
}
