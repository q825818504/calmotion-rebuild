import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 桌面小组件通道 — 对应原工程 `package:fitness/small_widget/record_widget_channel.dart`。
///
/// 双通道设计（与原应用一致）：
/// 1. **数据下行**：Dart 把当日快照写入 `SharedPreferences("widget.data")`
///    （Flutter 会自动加 `flutter.` 前缀，原生侧读取 `flutter.widget.data`），
///    再通过 MethodChannel 通知原生刷新。
/// 2. **路由上行**：小组件被点击时打开 `calmotion://widget/<route>`，
///    原生 `MainActivity.onNewIntent` 解析后通过 `openRoute` 回传。
class RecordWidgetChannel {
  RecordWidgetChannel._();

  static const MethodChannel _channel = MethodChannel('com.jk.fitness/widget');

  /// SharedPreferences key（原生端实际读 `flutter.widget.data`）
  static const String prefsKey = 'widget.data';

  static final StreamController<String> _routeController =
      StreamController<String>.broadcast();

  /// 小组件点击路由流
  static Stream<String> get routes => _routeController.stream;

  static String? _initialRoute;

  /// 冷启动时小组件带入的路由（消费后清空）
  static String? get initialRoute => _initialRoute;

  static bool _inited = false;

  /// 在 `main()` 里调用一次
  static void init() {
    if (_inited) return;
    _inited = true;

    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'openRoute') {
        final dynamic arg = call.arguments;
        if (arg is String && arg.isNotEmpty) {
          _routeController.add(arg);
        }
      }
      return null;
    });

    _readInitialRoute();
  }

  static Future<void> _readInitialRoute() async {
    try {
      final String? route =
          await _channel.invokeMethod<String>('getInitialRoute');
      if (route != null && route.isNotEmpty) _initialRoute = route;
    } catch (_) {
      // 非 Android 平台或原生未就绪时忽略
    }
  }

  /// 消费冷启动路由
  static Future<String?> consumeInitialRoute() async {
    try {
      final String? route =
          await _channel.invokeMethod<String>('consumeInitialRoute');
      return route ?? _initialRoute;
    } catch (_) {
      final String? r = _initialRoute;
      return r;
    } finally {
      _initialRoute = null;
    }
  }

  /// 把快照写入 SharedPreferences 并通知原生重绘
  static Future<bool> push(Map<String, dynamic> snapshot) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, jsonEncode(snapshot));
    try {
      final dynamic ok = await _channel.invokeMethod<bool>('refreshWidgets');
      return ok ?? false;
    } catch (_) {
      // 桌面无小组件时原生仍会尝试刷新，失败不影响主流程
      return false;
    }
  }
}
