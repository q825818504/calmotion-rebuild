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

  String? raw(String scope, [String? sub]) =>
      _prefs.getString(_key(scope, sub));

  /// 按「去掉前缀的完整键」读（合并导入时需要动态键）
  String? rawByKey(String keyWithoutPrefix) =>
      _prefs.getString(_prefix + keyWithoutPrefix);

  /// 按「去掉前缀的完整键」写
  Future<void> setByKey(String keyWithoutPrefix, String value) =>
      _prefs.setString(_prefix + keyWithoutPrefix, value);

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

  /// 全部本地键（去掉前缀，便于导出时不暴露实现细节）
  List<String> get keys => _prefs
      .getKeys()
      .where((String k) => k.startsWith(_prefix))
      .map((String k) => k.substring(_prefix.length))
      .toList()
    ..sort();

  /// 导出全部数据：`{ "profile": "{...}", "diary.2026-12-06": "[...]" }`
  ///
  /// 值统一按字符串原样导出（底层存的就是 JSON 字符串或标量），
  /// 恢复时不需要再做类型推断。
  Map<String, String> dumpAll() {
    final Map<String, String> out = <String, String>{};
    for (final String k in keys) {
      final Object? v = _prefs.get(_prefix + k);
      if (v == null) continue;
      out[k] = v is String ? v : v.toString();
    }
    return out;
  }

  /// 从导出结果恢复：先清空再逐条写入
  Future<int> restoreAll(Map<String, dynamic> data, {bool wipe = true}) async {
    if (wipe) await clearAll();
    int n = 0;
    for (final MapEntry<String, dynamic> e in data.entries) {
      final String k = e.key;
      final dynamic v = e.value;
      if (k.isEmpty || v == null) continue;
      // 旧版本遗留的索引键不再使用，恢复时直接丢弃
      if (k.startsWith('meta.')) continue;
      if (v is int) {
        await _prefs.setInt(_prefix + k, v);
      } else if (v is bool) {
        await _prefs.setBool(_prefix + k, v);
      } else if (v is double) {
        await _prefs.setString(_prefix + k, v.toString());
      } else {
        await _prefs.setString(_prefix + k, v.toString());
      }
      n++;
    }
    return n;
  }

  /// 清空所有本地数据（设置页「清除数据」用）
  Future<void> clearAll() async {
    final Iterable<String> all =
        _prefs.getKeys().where((String k) => k.startsWith(_prefix)).toList();
    for (final String k in all) {
      await _prefs.remove(k);
    }
  }

  /// 已占用键数量（调试用）
  int get keyCount =>
      _prefs.getKeys().where((String k) => k.startsWith(_prefix)).length;
}
