import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 本地键值存储 —— 本地无限制版的数据底座。
///
/// 设计原则：
/// 1. **零网络**：所有数据只落本地，App 断网/飞行模式功能完整。
/// 2. **无账号**：不区分用户，单机单档案。
/// 3. **无限制**：不设次数、额度、会员等级。
///
/// 存储层用 `SharedPreferences`（与 Flutter 生态一致、无需 sqflite 的平台配置），
/// 数据以 JSON 字符串按「集合名 + 键」组织，例如：
/// - `local.diary.2026-12-06`  → 当日饮食/运动记录数组
/// - `local.fasting.state`     → 断食状态
/// - `local.profile`           → 身体资料与目标
/// - `local.records.body`      → 体重/体成分历史
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;

  static LocalStore? _instance;

  static LocalStore get I {
    final LocalStore? s = _instance;
    if (s == null) {
      throw StateError('LocalStore 未初始化，请先 await LocalStore.init()');
    }
    return s;
  }

  static Future<LocalStore> init() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return _instance = LocalStore._(p);
  }

  static const String _prefix = 'local.';

  String _key(String scope, [String? sub]) =>
      sub == null ? '$_prefix$scope' : '$_prefix$scope.$sub';

  // ── 原始读写 ────────────────────────────────────────────────

  String? raw(String scope, [String? sub]) => _prefs.getString(_key(scope, sub));

  Future<void> setRaw(String scope, String value, [String? sub]) async {
    await _prefs.setString(_key(scope, sub), value);
  }

  Future<void> remove(String scope, [String? sub]) async {
    await _prefs.remove(_key(scope, sub));
  }

  // ── JSON ────────────────────────────────────────────────────

  Map<String, dynamic> readMap(String scope, [String? sub]) {
    final String? s = raw(scope, sub);
    if (s == null || s.isEmpty) return <String, dynamic>{};
    try {
      final dynamic d = jsonDecode(s);
      return d is Map<String, dynamic> ? d : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> writeMap(
    String scope,
    Map<String, dynamic> value, [
    String? sub,
  ]) =>
      setRaw(scope, jsonEncode(value), sub);

  List<Map<String, dynamic>> readList(String scope, [String? sub]) {
    final String? s = raw(scope, sub);
    if (s == null || s.isEmpty) return <Map<String, dynamic>>[];
    try {
      final dynamic d = jsonDecode(s);
      if (d is! List) return <Map<String, dynamic>>[];
      return d.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<void> writeList(
    String scope,
    List<Map<String, dynamic>> value, [
    String? sub,
  ]) =>
      setRaw(scope, jsonEncode(value), sub);

  // ── 简单值 ──────────────────────────────────────────────────

  int readInt(String scope, {int def = 0, String? sub}) =>
      _prefs.getInt(_key(scope, sub)) ?? def;

  Future<void> writeInt(String scope, int value, {String? sub}) async {
    await _prefs.setInt(_key(scope, sub), value);
  }

  bool readBool(String scope, {bool def = false, String? sub}) =>
      _prefs.getBool(_key(scope, sub)) ?? def;

  Future<void> writeBool(String scope, bool value, {String? sub}) async {
    await _prefs.setBool(_key(scope, sub), value);
  }

  // ── 维护 ────────────────────────────────────────────────────

  /// 清空所有本地数据（设置页「清除数据」用）
  Future<void> clearAll() async {
    final Iterable<String> keys =
        _prefs.getKeys().where((String k) => k.startsWith(_prefix)).toList();
    for (final String k in keys) {
      await _prefs.remove(k);
    }
  }

  /// 已占用键数量（调试用）
  int get keyCount => _prefs.getKeys().where((String k) => k.startsWith(_prefix)).length;
}
