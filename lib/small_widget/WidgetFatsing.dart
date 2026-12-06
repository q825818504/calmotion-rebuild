/// 断食器小组件数据 —— 对应原工程 `package:fitness/small_widget/WidgetFatsing.dart`。
///
/// 注：原工程文件名把 `Fasting` 拼成了 `Fatsing`，此处保留原拼写以维持结构一致。
class WidgetFasting {
  const WidgetFasting({
    this.state = 0,
    this.startAtMillis = 0,
    this.planHours = 16,
  });

  /// 0 未开始 / 1 断食中 / 2 已完成
  final int state;

  /// 断食开始时间（毫秒时间戳，0 表示未开始）
  final int startAtMillis;

  /// 断食窗口小时数（如 16:8 里的 16）
  final int planHours;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fastingState': state,
        'fastingStartAt': startAtMillis,
        'fastingPlanHours': planHours,
      };

  factory WidgetFasting.from({
    required int state,
    DateTime? startAt,
    required int planHours,
  }) =>
      WidgetFasting(
        state: state,
        startAtMillis: startAt?.millisecondsSinceEpoch ?? 0,
        planHours: planHours,
      );
}
