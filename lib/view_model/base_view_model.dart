import 'package:flutter/foundation.dart';

import '../constant/constant.dart';
import 'page_state.dart';

/// ViewModel 基类 —— 对应原工程 `lib/view_model/base_view_model.dart`。
///
/// 本地版去掉了原实现里的 `post()` / `get()` 与接口命名空间：
/// 数据读写一律走各 Model 内的 `LocalRepository`。
abstract class BaseViewModel extends ChangeNotifier {
  BaseViewModel({this.tag = ''});

  final String tag;

  PageStatus _status = PageStatus.idle;
  PageStatus get status => _status;

  String _error = '';
  String get error => _error;

  bool _disposed = false;
  bool get isDisposed => _disposed;

  /// 本地日期游标（大部分页面以"天"为单位）
  DateTime day = DateTime.now();

  set statusOf(PageStatus v) {
    if (_status == v) return;
    _status = v;
    safeNotify();
  }

  void setError(String message) {
    _error = message;
    _status = PageStatus.error;
    safeNotify();
  }

  void clearError() {
    _error = '';
    safeNotify();
  }

  void safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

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

  void backToToday() {
    day = DateTime.now();
    safeNotify();
  }

  bool get isToday {
    final DateTime now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  /// 相对今天的日期描述
  String get dayLabel {
    final DateTime now = DateTime.now();
    final int delta = DateTime(day.year, day.month, day.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    return switch (delta) {
      0 => '今天',
      -1 => '昨天',
      -2 => '前天',
      1 => '明天',
      _ => '${day.month}月${day.day}日',
    };
  }

  /// 默认份量单位（原工程 `constant.dart` 同源）
  String get defaultHeftUnit => '份';

  static const int periodBreakfast = Constant.periodBreakfast;
  static const int periodLunch = Constant.periodLunch;
  static const int periodDinner = Constant.periodDinner;
  static const int periodSnack = Constant.periodSnack;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @protected
  void log(String message) {
    if (kDebugMode) {
      debugPrint('[$runtimeType] $message');
    }
  }
}
