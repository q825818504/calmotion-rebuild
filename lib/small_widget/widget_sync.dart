import '../bean/HomeData.dart';
import 'WidgetCalorie.dart';
import 'WidgetFatsing.dart';
import 'WidgetHotMap.dart';
import 'record_widget_channel.dart';

/// 小组件快照汇总与推送 —— 对应原工程 `small_widget/` 四个文件的编排层。
///
/// 调用时机：
/// - 首页数据加载完成（`HotModel.load`）
/// - 断食状态变化（开始 / 结束 / 放弃）
/// - 记录饮食 / 运动 / 喝水之后
class WidgetSync {
  WidgetSync._();

  static HomeData? _lastHome;
  static WidgetFasting _fasting = const WidgetFasting();
  static WidgetHotMap _hotMap = const WidgetHotMap();

  static void updateHome(HomeData d) {
    _lastHome = d;
    push();
  }

  static void updateFasting({
    required int state,
    DateTime? startAt,
    required int planHours,
  }) {
    _fasting = WidgetFasting.from(
      state: state,
      startAt: startAt,
      planHours: planHours,
    );
    push();
  }

  static void updateHotMap(WidgetHotMap map) {
    _hotMap = map;
    push();
  }

  /// 合并成原生侧读取的单一 JSON
  static Map<String, dynamic> snapshot() {
    final WidgetCalorie calorie = _lastHome == null
        ? const WidgetCalorie()
        : WidgetCalorie.fromHome(_lastHome!);
    return <String, dynamic>{
      ...calorie.toJson(),
      ..._fasting.toJson(),
      ..._hotMap.toJson(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static Future<void> push() => RecordWidgetChannel.push(snapshot());
}
