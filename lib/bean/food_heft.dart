import '../local/json_safe.dart';

/// 食物份量 —— `bean/food_heft.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class FoodHeft {
  const FoodHeft({
    this.foodHeftId = 0,
    this.foodId = 0,
    this.heft = 0,
    this.heftUnit = '',
    this.gram = 0,
    this.calorie = 0,
    this.isDefault = false,
  });

  final int foodHeftId;
  final int foodId;
  final double heft;
  final String heftUnit;
  final double gram;
  final double calorie;
  final bool isDefault;

  static const FoodHeft empty = FoodHeft();

  factory FoodHeft.fromJson(Map<String, dynamic> j) => FoodHeft(
        foodHeftId: j.intOf('foodHeftId'),
        foodId: j.intOf('foodId'),
        heft: j.doubleOf('heft'),
        heftUnit: j.strOf('heftUnit'),
        gram: j.doubleOf('gram'),
        calorie: j.doubleOf('calorie'),
        isDefault: j.boolOf('isDefault'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodHeftId': foodHeftId,
        'foodId': foodId,
        'heft': heft,
        'heftUnit': heftUnit,
        'gram': gram,
        'calorie': calorie,
        'isDefault': isDefault,
      };
}
