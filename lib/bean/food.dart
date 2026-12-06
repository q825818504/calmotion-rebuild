import '../local/json_safe.dart';

/// 食物 —— 对应原工程 `package:fitness/bean/food.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class Food {
  const Food({
    this.foodId = 0,
    this.foodName = '',
    this.foodPic = '',
    this.brand = '',
    this.foodType = 0,
    this.calorie = 0,
    this.carbohydrate = 0,
    this.protein = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.calcium = 0,
    this.iron = 0,
    this.cholesterol = 0,
    this.foodScore = 0,
    this.isCustom = false,
    this.isCollect = false,
    this.unit = '',
    this.unitGram = 0,
  });

  final int foodId;
  final String foodName;
  final String foodPic;
  final String brand;
  final int foodType;
  final double calorie;
  final double carbohydrate;
  final double protein;
  final double fat;
  final double fiber;
  final double sodium;
  final double calcium;
  final double iron;
  final double cholesterol;
  final int foodScore;
  final bool isCustom;
  final bool isCollect;
  final String unit;

  /// 一个单位的克重（如 1 碗米饭 = 150g）；0 表示未知，按 100g 处理
  final double unitGram;

  static const Food empty = Food();

  factory Food.fromJson(Map<String, dynamic> j) => Food(
        foodId: j.intOf('foodId'),
        foodName: j.strOf('foodName'),
        foodPic: j.strOf('foodPic'),
        brand: j.strOf('brand'),
        foodType: j.intOf('foodType'),
        calorie: j.doubleOf('calorie'),
        carbohydrate: j.doubleOf('carbohydrate'),
        protein: j.doubleOf('protein'),
        fat: j.doubleOf('fat'),
        fiber: j.doubleOf('fiber'),
        sodium: j.doubleOf('sodium'),
        calcium: j.doubleOf('calcium'),
        iron: j.doubleOf('iron'),
        cholesterol: j.doubleOf('cholesterol'),
        foodScore: j.intOf('foodScore'),
        isCustom: j.boolOf('isCustom'),
        isCollect: j.boolOf('isCollect'),
        unit: j.strOf('unit'),
        unitGram: j.doubleOf('unitGram', 100),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodId': foodId,
        'foodName': foodName,
        'foodPic': foodPic,
        'brand': brand,
        'foodType': foodType,
        'calorie': calorie,
        'carbohydrate': carbohydrate,
        'protein': protein,
        'fat': fat,
        'fiber': fiber,
        'sodium': sodium,
        'calcium': calcium,
        'iron': iron,
        'cholesterol': cholesterol,
        'foodScore': foodScore,
        'isCustom': isCustom,
        'isCollect': isCollect,
        'unit': unit,
        'unitGram': unitGram,
      };
}
