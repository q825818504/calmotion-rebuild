import '../local/json_safe.dart';

/// AI 营养估算 —— `bean/AiNutrition.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class AiNutrition {
  const AiNutrition({
    this.aiFoodName = '',
    this.aiEstimate = false,
    this.aiNutrition = '',
    this.calorie = 0,
    this.carbohydrate = 0,
    this.protein = 0,
    this.fat = 0,
    this.heft = 0,
    this.heftUnit = '',
    this.confidence = 0,
  });

  final String aiFoodName;
  final bool aiEstimate;
  final String aiNutrition;
  final double calorie;
  final double carbohydrate;
  final double protein;
  final double fat;
  final double heft;
  final String heftUnit;
  final double confidence;

  static const AiNutrition empty = AiNutrition();

  factory AiNutrition.fromJson(Map<String, dynamic> j) => AiNutrition(
        aiFoodName: j.strOf('aiFoodName'),
        aiEstimate: j.boolOf('aiEstimate'),
        aiNutrition: j.strOf('aiNutrition'),
        calorie: j.doubleOf('calorie'),
        carbohydrate: j.doubleOf('carbohydrate'),
        protein: j.doubleOf('protein'),
        fat: j.doubleOf('fat'),
        heft: j.doubleOf('heft'),
        heftUnit: j.strOf('heftUnit'),
        confidence: j.doubleOf('confidence'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'aiFoodName': aiFoodName,
        'aiEstimate': aiEstimate,
        'aiNutrition': aiNutrition,
        'calorie': calorie,
        'carbohydrate': carbohydrate,
        'protein': protein,
        'fat': fat,
        'heft': heft,
        'heftUnit': heftUnit,
        'confidence': confidence,
      };
}
