import '../local/json_safe.dart';

/// 食谱 —— 对应原工程 `package:fitness/bean/FoodRecipe.dart`。
///
/// 本地版保留「一份食谱 = 若干食物 + 每日循环天数」的核心结构，
/// 去掉云端字段（审核状态、作者、公开/私有、贡献奖励等）。
class Recipe {
  const Recipe({
    this.id = 0,
    this.name = '',
    this.desc = '',
    this.coverAsset = '',
    this.days = 1,
    this.items = const <RecipeItem>[],
    this.createdAt = 0,
  });

  final int id;
  final String name;
  final String desc;

  /// 封面资源路径（留空时用默认图）
  final String coverAsset;

  /// 循环天数
  final int days;

  final List<RecipeItem> items;
  final int createdAt;

  static const Recipe empty = Recipe();

  double get totalCalorie =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.calorie);

  double get totalCarb =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.carb);

  double get totalProtein =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.protein);

  double get totalFat =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.fat);

  /// 每日热量 = 单份总热量（食谱按"一天这几顿"组织）
  double get dailyCalorie => totalCalorie;

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
        id: j.intOf('id'),
        name: j.strOf('name'),
        desc: j.strOf('desc'),
        coverAsset: j.strOf('coverAsset'),
        days: j.intOf('days', 1),
        createdAt: j.intOf('createdAt'),
        items: j.listOf<RecipeItem>('items', RecipeItem.fromJson),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'desc': desc,
        'coverAsset': coverAsset,
        'days': days,
        'createdAt': createdAt,
        'items': items.map((RecipeItem e) => e.toJson()).toList(),
      };

  Recipe copyWith({
    String? name,
    String? desc,
    String? coverAsset,
    int? days,
    List<RecipeItem>? items,
  }) =>
      Recipe(
        id: id,
        name: name ?? this.name,
        desc: desc ?? this.desc,
        coverAsset: coverAsset ?? this.coverAsset,
        days: days ?? this.days,
        items: items ?? this.items,
        createdAt: createdAt,
      );
}

/// 食谱中的一项食物
class RecipeItem {
  const RecipeItem({
    this.foodId = 0,
    this.name = '',
    this.meal = 1,
    this.gram = 100,
    this.calorie = 0,
    this.carb = 0,
    this.protein = 0,
    this.fat = 0,
  });

  final int foodId;
  final String name;

  /// 1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐
  final int meal;

  final double gram;
  final double calorie;
  final double carb;
  final double protein;
  final double fat;

  String get mealName => switch (meal) {
        1 => '早餐',
        2 => '午餐',
        3 => '晚餐',
        _ => '加餐',
      };

  factory RecipeItem.fromJson(Map<String, dynamic> j) => RecipeItem(
        foodId: j.intOf('foodId'),
        name: j.strOf('name'),
        meal: j.intOf('meal', 1),
        gram: j.doubleOf('gram', 100),
        calorie: j.doubleOf('calorie'),
        carb: j.doubleOf('carb'),
        protein: j.doubleOf('protein'),
        fat: j.doubleOf('fat'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodId': foodId,
        'name': name,
        'meal': meal,
        'gram': gram,
        'calorie': calorie,
        'carb': carb,
        'protein': protein,
        'fat': fat,
      };
}
