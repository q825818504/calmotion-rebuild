import 'dart:math' as math;

/// 热力图小组件数据 —— 对应原工程 `package:fitness/small_widget/WidgetHotMap.dart`。
///
/// 接口：`getCalorieHeapmap` / `getSportHeapmap`
/// 原生侧：`CalorieMapProvider` / `SportMapProvider` + `HeatmapFactory`
/// 色阶：`#EBEDF0 #D4F1D7 #B1E4B4 #86CE97 #5CB370 #36AE52`（0~5 级）
class WidgetHotMap {
  const WidgetHotMap({
    this.calorie = const <int>[],
    this.sport = const <int>[],
  });

  /// 近 30 天热量强度（0~5）
  final List<int> calorie;

  /// 近 30 天运动强度（0~5）
  final List<int> sport;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'heatCalorie': calorie,
        'heatSport': sport,
      };

  /// 把原始数值序列换算成 0~5 等级。
  /// 以序列内最大值为 5 级基准，零值保持 0 级。
  static List<int> levels(List<double> raw, {int buckets = 5}) {
    if (raw.isEmpty) return const <int>[];
    final double maxV = raw.reduce(math.max);
    if (maxV <= 0) return List<int>.filled(raw.length, 0);
    return raw
        .map((double v) => v <= 0
            ? 0
            : (v / maxV * buckets).ceil().clamp(1, buckets))
        .toList();
  }

  factory WidgetHotMap.fromRaw({
    List<double> calorieRaw = const <double>[],
    List<double> sportRaw = const <double>[],
  }) =>
      WidgetHotMap(
        calorie: levels(calorieRaw),
        sport: levels(sportRaw),
      );
}
