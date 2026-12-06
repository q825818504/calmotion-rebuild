import '../local/json_safe.dart';

/// 营养分析 —— `bean/nutrition_analysis.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class NutritionAnalysis {
  const NutritionAnalysis({
    this.nutritionOk = false,
    this.nutritionOverWarning = '',
    this.nutritionPicList = '',
    this.calorie = 0,
    this.carbohydrate = 0,
    this.protein = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.suggest = '',
  });

  final bool nutritionOk;
  final String nutritionOverWarning;
  final String nutritionPicList;
  final double calorie;
  final double carbohydrate;
  final double protein;
  final double fat;
  final double fiber;
  final double sodium;
  final String suggest;

  static const NutritionAnalysis empty = NutritionAnalysis();

  factory NutritionAnalysis.fromJson(Map<String, dynamic> j) =>
      NutritionAnalysis(
        nutritionOk: j.boolOf('nutritionOk'),
        nutritionOverWarning: j.strOf('nutritionOverWarning'),
        nutritionPicList: j.strOf('nutritionPicList'),
        calorie: j.doubleOf('calorie'),
        carbohydrate: j.doubleOf('carbohydrate'),
        protein: j.doubleOf('protein'),
        fat: j.doubleOf('fat'),
        fiber: j.doubleOf('fiber'),
        sodium: j.doubleOf('sodium'),
        suggest: j.strOf('suggest'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'nutritionOk': nutritionOk,
        'nutritionOverWarning': nutritionOverWarning,
        'nutritionPicList': nutritionPicList,
        'calorie': calorie,
        'carbohydrate': carbohydrate,
        'protein': protein,
        'fat': fat,
        'fiber': fiber,
        'sodium': sodium,
        'suggest': suggest,
      };
}
