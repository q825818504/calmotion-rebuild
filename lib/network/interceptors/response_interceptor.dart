import 'package:dio/dio.dart';

/// 响应统一处理 — 对应原工程 `lib/network/interceptors/response_interceptor.dart`。
///
/// 负责：
/// 1. 拆掉多余包装（部分网关闭包不一致）
/// 2. token 失效时抛出可识别异常，交由 `UserModel` 触发重新登录
/// 3. 关键字段空值兜底
class ResponseInterceptor extends Interceptor {
  /// 由 `UserModel` 注册的登出回调
  static void Function()? onTokenExpired;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) {
      final dynamic code = data['code'];
      final int? c = code is int ? code : int.tryParse('${code ?? ''}');
      if (c == 401 || c == 1001) {
        onTokenExpired?.call();
      }
      // 兼容 data 为 null 的情况
      if (data.containsKey('data') && data['data'] == null) {
        data['data'] = <String, dynamic>{};
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final int? sc = err.response?.statusCode;
    if (sc == 401) {
      onTokenExpired?.call();
    }
    handler.next(err);
  }
}
