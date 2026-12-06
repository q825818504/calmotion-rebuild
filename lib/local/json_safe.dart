/// JSON 安全取值 —— 原先放在 `local/json_safe.dart`。
///
/// 本地版不联网，但服务端历史数据/导入的 JSON 仍可能是 int/double/String 混杂，
/// 因此保留这套兜底转换。
library;

extension JsonSafe on Map<String, dynamic> {
  int intOf(String k, [int def = 0]) {
    final dynamic v = this[k];
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? def;
    return def;
  }

  double doubleOf(String k, [double def = 0]) {
    final dynamic v = this[k];
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? def;
    return def;
  }

  String strOf(String k, [String def = '']) {
    final dynamic v = this[k];
    if (v == null) return def;
    return v.toString();
  }

  bool boolOf(String k, [bool def = false]) {
    final dynamic v = this[k];
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v == '1' || v.toLowerCase() == 'true';
    return def;
  }

  List<T> listOf<T>(String k, T Function(Map<String, dynamic>) parser) {
    final dynamic v = this[k];
    if (v is! List) return <T>[];
    return v.whereType<Map<String, dynamic>>().map(parser).toList();
  }

  /// 取子对象
  Map<String, dynamic> mapOf(String k) {
    final dynamic v = this[k];
    if (v is Map<String, dynamic>) return v;
    return <String, dynamic>{};
  }
}
