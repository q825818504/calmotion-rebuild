import 'package:dio/dio.dart';

import '../../constant/constant.dart';

/// 请求头注入 — 对应原工程 `lib/network/interceptors/header_interceptor.dart`。
///
/// 原工程通过 `SharedPreferences` 读取 token / 语言 / 地区，
/// 这里改为由 `HttpManager` 持有的内存态，避免拦截器里做异步 IO。
class HeaderInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final Map<String, dynamic> h = options.headers;
    h.putIfAbsent('X-App-Ver', () => Constant.versionName);
    h.putIfAbsent('X-App-Code', () => '${Constant.versionCode}');
    h.putIfAbsent('X-Platform', () => 'android');

    // 七牛上传不走业务网关的鉴权头
    if (options.uri.host.contains('qiniu')) {
      h.remove('Authorization');
      h.remove('token');
    }

    // 设备指纹（原工程 flutter_bugly + device_info_plus 组合）
    h.putIfAbsent('X-Device-Id', () => _deviceId);
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }

  String _deviceId = '';
  set deviceId(String v) => _deviceId = v;
}
