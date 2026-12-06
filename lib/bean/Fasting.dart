import '../local/json_safe.dart';

/// 断食状态 —— `bean/Fasting.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class Fasting {
  const Fasting({
    this.fastingId = 0,
    this.fastingPlan = '',
    this.fastingPlanWithPeriod = '',
    this.fastingStartTime = '',
    this.fastingEndTime = '',
    this.fastingStatus = 0,
    this.fastingHourTotal = 0,
    this.planHours = 0,
    this.planEatHours = 0,
  });

  final int fastingId;
  final String fastingPlan;
  final String fastingPlanWithPeriod;
  final String fastingStartTime;
  final String fastingEndTime;
  final int fastingStatus;
  final double fastingHourTotal;
  final int planHours;
  final int planEatHours;

  static const Fasting empty = Fasting();

  factory Fasting.fromJson(Map<String, dynamic> j) => Fasting(
        fastingId: j.intOf('fastingId'),
        fastingPlan: j.strOf('fastingPlan'),
        fastingPlanWithPeriod: j.strOf('fastingPlanWithPeriod'),
        fastingStartTime: j.strOf('fastingStartTime'),
        fastingEndTime: j.strOf('fastingEndTime'),
        fastingStatus: j.intOf('fastingStatus'),
        fastingHourTotal: j.doubleOf('fastingHourTotal'),
        planHours: j.intOf('planHours'),
        planEatHours: j.intOf('planEatHours'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fastingId': fastingId,
        'fastingPlan': fastingPlan,
        'fastingPlanWithPeriod': fastingPlanWithPeriod,
        'fastingStartTime': fastingStartTime,
        'fastingEndTime': fastingEndTime,
        'fastingStatus': fastingStatus,
        'fastingHourTotal': fastingHourTotal,
        'planHours': planHours,
        'planEatHours': planEatHours,
      };
}
