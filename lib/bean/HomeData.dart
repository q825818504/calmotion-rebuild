import '../local/json_safe.dart';
import 'Diary.dart';

/// 首页聚合数据 — 对应原工程 `package:fitness/bean/HomeData.dart`。
///
/// 字段名取自 `libapp.so` JSON key 提取：
/// `calorie` `calorieIn` `calorieOut` `calorieGap` `carbohydrate` `protein` `fat`
/// `water` `carbohydrateGrams` `proteinGrams` `fatGrams`
/// `carbohydratePlan` `proteinPlan` `fatPlan` `foods` `sport`
class HomeData {
  const HomeData({
    this.calorie = 0,
    this.calorieIn = 0,
    this.calorieOut = 0,
    this.calorieGap = 0,
    this.carbohydrate = 0,
    this.protein = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.calcium = 0,
    this.iron = 0,
    this.cholesterol = 0,
    this.carbohydratePlan = 0,
    this.proteinPlan = 0,
    this.fatPlan = 0,
    this.water = 0,
    this.waterIntakePlanDaily = 0,
    this.foodList = const <DiaryItem>[],
    this.sportList = const <DiaryItem>[],
    this.fastingState = 0,
    this.weight = 0,
    this.targetWeight = 0,
  });

  /// 每日预算热量
  final double calorie;

  /// 已摄入
  final double calorieIn;

  /// 运动消耗
  final double calorieOut;

  /// 剩余可摄入 = calorie + calorieOut - calorieIn
  final double calorieGap;

  final double carbohydrate;
  final double protein;
  final double fat;
  final double fiber;
  final double sodium;
  final double calcium;
  final double iron;
  final double cholesterol;

  final double carbohydratePlan;
  final double proteinPlan;
  final double fatPlan;

  /// 饮水（ml）
  final double water;
  final double waterIntakePlanDaily;

  final List<DiaryItem> foodList;
  final List<DiaryItem> sportList;

  /// 0 未开始 / 1 断食中 / 2 已完成
  final int fastingState;

  final double weight;
  final double targetWeight;

  double get remaining => calorieGap > 0 ? calorieGap : 0;
  double get over => calorieGap < 0 ? -calorieGap : 0;

  double get caloriePercent =>
      calorie <= 0 ? 0 : (calorieIn / calorie).clamp(0.0, 1.0);

  double get carbPercent => carbohydratePlan <= 0
      ? 0
      : (carbohydrate / carbohydratePlan).clamp(0.0, 1.0);
  double get proteinPercent =>
      proteinPlan <= 0 ? 0 : (protein / proteinPlan).clamp(0.0, 1.0);
  double get fatPercent => fatPlan <= 0 ? 0 : (fat / fatPlan).clamp(0.0, 1.0);

  /// 早餐 / 午餐 / 晚餐 / 加餐 分组
  List<DiaryItem> byPeriod(int period) =>
      foodList.where((DiaryItem e) => e.periodType == period).toList();

  double sumPeriod(int period) => byPeriod(period)
      .fold<double>(0, (double p, DiaryItem e) => p + e.calorie);

  factory HomeData.fromJson(Map<String, dynamic> j) {
    final List<DiaryItem> foods =
        j.listOf<DiaryItem>('foods', DiaryItem.fromJson);
    final List<DiaryItem> sports =
        j.listOf<DiaryItem>('sport', DiaryItem.fromJson);
    return HomeData(
      calorie: j.doubleOf('calorie', j.doubleOf('caloriePlan')),
      calorieIn: j.doubleOf('calorieIn'),
      calorieOut: j.doubleOf('calorieOut'),
      calorieGap: j.doubleOf('calorieGap'),
      carbohydrate: j.doubleOf('carbohydrate', j.doubleOf('carbohydrateGrams')),
      protein: j.doubleOf('protein', j.doubleOf('proteinGrams')),
      fat: j.doubleOf('fat', j.doubleOf('fatGrams')),
      fiber: j.doubleOf('fiber'),
      sodium: j.doubleOf('sodium'),
      calcium: j.doubleOf('calcium'),
      iron: j.doubleOf('iron'),
      cholesterol: j.doubleOf('cholesterol'),
      carbohydratePlan: j.doubleOf('carbohydratePlan'),
      proteinPlan: j.doubleOf('proteinPlan'),
      fatPlan: j.doubleOf('fatPlan'),
      water: j.doubleOf('water'),
      waterIntakePlanDaily: j.doubleOf('waterIntakePlanDaily', 2000),
      foodList: foods,
      sportList: sports,
      fastingState: j.intOf('fastingState'),
      weight: j.doubleOf('weight'),
      targetWeight: j.doubleOf('targetWeight'),
    );
  }

  /// 本地演示数据（离线时展示，避免白屏）
  factory HomeData.demo() => const HomeData(
        calorie: 1650,
        calorieIn: 860,
        calorieOut: 210,
        calorieGap: 1000,
        carbohydrate: 96,
        protein: 52,
        fat: 28,
        carbohydratePlan: 231,
        proteinPlan: 66,
        fatPlan: 51,
        water: 900,
        waterIntakePlanDaily: 2000,
        fastingState: 0,
        weight: 68.4,
        targetWeight: 62,
      );
}
