/// 统一响应包装 — 对应原工程 `lib/network/result.dart`。
///
/// 服务端返回结构（逆向自 `libapp.so` 中的响应解析字符串与 bean 命名）：
/// ```json
/// { "code": 200, "msg": "success", "data": {...} }
/// ```
class ApiResult<T> {
  const ApiResult({
    this.code = -1,
    this.msg = '',
    this.data,
    this.raw,
  });

  final int code;
  final String msg;
  final T? data;
  final Map<String, dynamic>? raw;

  static const int codeOk = 200;
  static const int codeTokenExpired = 401;

  bool get isOk => code == codeOk;

  factory ApiResult.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? parser,
  ) {
    final dynamic data = json['data'];
    return ApiResult<T>(
      code: _asInt(json['code']) ?? -1,
      msg: (json['msg'] ?? json['message'] ?? '') as String,
      data: parser == null ? data as T? : parser(data),
      raw: json,
    );
  }

  factory ApiResult.error(String msg, {int code = -1}) =>
      ApiResult<T>(code: code, msg: msg);

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    if (v is double) return v.toInt();
    return null;
  }

  @override
  String toString() => 'ApiResult(code: $code, msg: $msg)';
}

/// 分页响应
class PageResult<T> {
  const PageResult({
    this.list = const <Never>[],
    this.total = 0,
    this.page = 1,
    this.pageSize = 20,
    this.hasMore = false,
  });

  final List<T> list;
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemParser,
  ) {
    final dynamic rawList =
        json['list'] ?? json['records'] ?? json['rows'] ?? json['data'] ?? <dynamic>[];
    final List<T> items = (rawList as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(itemParser)
        .toList();
    final int total = ApiResult._asInt(json['total'] ?? json['count']) ?? items.length;
    final int page = ApiResult._asInt(json['page'] ?? json['current']) ?? 1;
    final int pageSize = ApiResult._asInt(json['pageSize'] ?? json['size']) ?? 20;
    return PageResult<T>(
      list: items,
      total: total,
      page: page,
      pageSize: pageSize,
      hasMore: page * pageSize < total,
    );
  }

  static PageResult<T> empty<T>() => PageResult<T>();
}

/// 业务异常
class ApiException implements Exception {
  ApiException(this.code, this.message);

  final int code;
  final String message;

  bool get isTokenExpired => code == ApiResult.codeTokenExpired;
  bool get isNetwork => code == -1;

  @override
  String toString() => message;
}

/// 安全取值辅助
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
}
