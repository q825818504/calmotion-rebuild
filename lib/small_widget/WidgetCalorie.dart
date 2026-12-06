import '../bean/HomeData.dart';

/// 今日热量小组件数据 —— 对应原工程 `package:fitness/small_widget/WidgetCalorie.dart`。
///
/// 输出字段与原生 `TodayWidgetSmallProvider` / `TodayWidgetMediumProvider`
/// 读取的 key 严格对应（见 `WidgetData.kt`）。
class WidgetCalorie {
  const WidgetCalorie({
    this.budget = 0,
    this.intake = 0,
    this.burn = 0,
    this.carb = 0,
    this.protein = 0,
    this.fat = 0,
    this.breakfast = 0,
    this.lunch = 0,
    this.dinner = 0,
    this.snack = 0,
    this.water = 0,
    this.waterPlan = 2000,
  });

  final double budget;
  final double intake;
  final double burn;
  final double carb;
  final double protein;
  final double fat;
  final double breakfast;
  final double lunch;
  final double dinner;
  final double snack;
  final double water;
  final double waterPlan;

  factory WidgetCalorie.fromHome(HomeData d) => WidgetCalorie(
        budget: d.calorie,
        intake: d.calorieIn,
        burn: d.calorieOut,
        carb: d.carbohydrate,
        protein: d.protein,
        fat: d.fat,
        breakfast: d.sumPeriod(1),
        lunch: d.sumPeriod(2),
        dinner: d.sumPeriod(3),
        snack: d.sumPeriod(4),
        water: d.water,
        waterPlan: d.waterIntakePlanDaily <= 0 ? 2000 : d.waterIntakePlanDaily,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'calorieBudget': budget,
        'calorieIn': intake,
        'calorieOut': burn,
        'carb': carb,
        'protein': protein,
        'fat': fat,
        'breakfast': breakfast,
        'lunch': lunch,
        'dinner': dinner,
        'snack': snack,
        'water': water,
        'waterPlan': waterPlan,
      };
}
