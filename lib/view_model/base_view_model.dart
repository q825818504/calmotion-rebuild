import 'package:flutter/foundation.dart';

import '../constant/constant.dart';
import '../network/http_manager.dart';
import '../network/result.dart';
import 'page_state.dart';

/// ViewModel 基类 — 对应原工程 `lib/view_model/base_view_model.dart`。
///
/// 原工程统一使用 `provider` + `ChangeNotifier`。
abstract class BaseViewModel extends ChangeNotifier {
  BaseViewModel({this.tag = ''});

  final String tag;

  PageStatus _status = PageStatus.idle;
  PageStatus get status => _status;

  String _error = '';
  String get error => _error;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  /// 本地日期分页游标（大部分页面以"天"为单位）
  DateTime day = DateTime.now();

  set statusOf(PageStatus v) {
    if (_status == v) return;
    _status = v;
    safeNotify();
  }

  void setError(String msg) {
    _error = msg;
    _status = PageStatus.error;
    safeNotify();
  }

  void safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  /// 统一请求封装：处理 loading / error / 空态
  Future<ApiResult<Map<String, dynamic>>> runRequest(
    Future<ApiResult<Map<String, dynamic>>> future, {
    bool showLoading = true,
    bool silentError = false,
  }) async {
    if (showLoading) {
      statusOf = _status == PageStatus.success
          ? PageStatus.refreshing
          : PageStatus.loading;
    }
    final ApiResult<Map<String, dynamic>> r = await future;
    if (r.isOk) {
      _status = PageStatus.success;
      _error = '';
    } else {
      _error = r.msg;
      if (!silentError) _status = PageStatus.error;
    }
    safeNotify();
    return r;
  }

  /// POST 简写
  Future<ApiResult<Map<String, dynamic>>> post(
    String method, {
    Object? body,
    Map<String, dynamic>? query,
    bool withToken = true,
  }) =>
      runRequest(
        HttpManager.I.post(method, body: body, query: query, withToken: withToken),
      );

  /// GET 简写
  Future<ApiResult<Map<String, dynamic>>> get(
    String method, {
    Map<String, dynamic>? query,
    bool withToken = true,
  }) =>
      runRequest(
        HttpManager.I.get(method, query: query, withToken: withToken),
      );

  String get dateKey =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  void shiftDay(int delta) {
    day = day.add(Duration(days: delta));
    safeNotify();
  }

  void setDay(DateTime value) {
    day = DateTime(value.year, value.month, value.day);
    safeNotify();
  }

  bool get isToday {
    final DateTime now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// 调试辅助
  @protected
  void log(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[$runtimeType] $message');
    }
  }

  static const String apiNs = Constant.apiNs;
}
