import '../local/json_safe.dart';

/// 身体目标计划 —— `bean/body_plan.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class BodyPlan {
  const BodyPlan({
    this.planId = 0,
    this.aimType = 0,
    this.aimValue = 0,
    this.currentWeight = 0,
    this.targetWeight = 0,
    this.startWeight = 0,
    this.startDate = '',
    this.endDate = '',
    this.speed = 0,
    this.isFinished = false,
  });

  final int planId;
  final int aimType;
  final double aimValue;
  final double currentWeight;
  final double targetWeight;
  final double startWeight;
  final String startDate;
  final String endDate;
  final double speed;
  final bool isFinished;

  static const BodyPlan empty = BodyPlan();

  factory BodyPlan.fromJson(Map<String, dynamic> j) => BodyPlan(
        planId: j.intOf('planId'),
        aimType: j.intOf('aimType'),
        aimValue: j.doubleOf('aimValue'),
        currentWeight: j.doubleOf('currentWeight'),
        targetWeight: j.doubleOf('targetWeight'),
        startWeight: j.doubleOf('startWeight'),
        startDate: j.strOf('startDate'),
        endDate: j.strOf('endDate'),
        speed: j.doubleOf('speed'),
        isFinished: j.boolOf('isFinished'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'planId': planId,
        'aimType': aimType,
        'aimValue': aimValue,
        'currentWeight': currentWeight,
        'targetWeight': targetWeight,
        'startWeight': startWeight,
        'startDate': startDate,
        'endDate': endDate,
        'speed': speed,
        'isFinished': isFinished,
      };
}
