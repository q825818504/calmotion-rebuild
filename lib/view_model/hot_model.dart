import 'package:flutter/foundation.dart';

import '../bean/HomeData.dart';
import '../constant/api_path.dart';
import '../network/http_manager.dart';
import '../network/result.dart';
import '../small_widget/widget_sync.dart';
import 'base_view_model.dart';
import 'page_state.dart';

/// 首页状态 — 对应原工程 `package:fitness/view_model/hot_model.dart`。
class HotModel extends BaseViewModel {
  HotModel() : super(tag: 'hot');

  HomeData _data = HomeData.demo();
  HomeData get data => _data;

  bool _offline = false;
  bool get offline => _offline;

  /// 当前选中的饮食时段（弹出添加时使用）
  int selectedPeriod = 1;

  /// 最近常吃（本地缓存后排展示）
  final List<String> recentFoods = <String>[];

  @override
  void shiftDay(int delta) {
    super.shiftDay(delta);
    load();
  }

  Future<void> load({bool silent = false}) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.GetDiaryByDay,
      body: <String, dynamic>{'date': dateKey},
    );
    if (r.isOk) {
      _offline = false;
      _data = HomeData.fromJson(r.data ?? <String, dynamic>{});
      statusOf = _data.foodList.isEmpty && _data.sportList.isEmpty
          ? PageStatus.empty
          : PageStatus.success;
    } else {
      // 离线兜底：保留 demo 数据，页面可交互
      _offline = true;
      if (!silent) {
        _data = HomeData.demo();
      }
      statusOf = PageStatus.success;
    }
    // 同步桌面小组件（今日饮食热量 / 分析 / 快捷入口）
    WidgetSync.updateHome(_data);
    safeNotify();
  }

  Future<ApiResult<Map<String, dynamic>>> addFoodRecord({
    required int foodId,
    required double heft,
    required int period,
    String eatTime = '',
  }) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.AddFoodRecord,
      body: <String, dynamic>{
        'foodId': foodId,
        'heft': heft,
        'foodPeriodType': period,
        'date': dateKey,
        'eatTime': eatTime,
      },
    );
    if (r.isOk) await load(silent: true);
    return r;
  }

  Future<ApiResult<Map<String, dynamic>>> addSportRecord({
    required int sportId,
    required int minutes,
  }) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.AddSportRecord,
      body: <String, dynamic>{
        'sportId': sportId,
        'sportMinutes': minutes,
        'date': dateKey,
      },
    );
    if (r.isOk) await load(silent: true);
    return r;
  }

  Future<ApiResult<Map<String, dynamic>>> addWater(double ml) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.QuickAfterRecord,
      body: <String, dynamic>{'water': ml, 'date': dateKey},
    );
    if (r.isOk) await load(silent: true);
    return r;
  }

  Future<ApiResult<Map<String, dynamic>>> deleteRecord(int id) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.DeleteRecord,
      body: <String, dynamic>{'id': id, 'date': dateKey},
    );
    if (r.isOk) await load(silent: true);
    return r;
  }

  void selectPeriod(int p) {
    selectedPeriod = p;
    safeNotify();
  }

  @override
  @protected
  void log(String message) => super.log(message);
}
