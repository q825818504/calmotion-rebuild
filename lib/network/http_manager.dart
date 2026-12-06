import 'dart:async';

import 'package:dio/dio.dart';

import '../constant/api_path.dart';
import '../constant/constant.dart';
import 'interceptors/header_interceptor.dart';
import 'interceptors/response_interceptor.dart';
import 'result.dart';

/// Dio 封装 — 对应原工程 `lib/network/http_manager.dart`。
///
/// 拦截链顺序与原工程一致：
/// `HeaderInterceptor` → `ResponseInterceptor` →（debug）`JsonPrettyPrinter`
class HttpManager {
  HttpManager._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Constant.baseUrlProd,
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: <String, dynamic>{
          'Accept': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(HeaderInterceptor());
    _dio.interceptors.add(ResponseInterceptor());
  }

  static final HttpManager instance = HttpManager._();
  static HttpManager get I => instance;

  late final Dio _dio;
  Dio get dio => _dio;

  /// 当前 token（由 `UserModel`/`SharedPreferences` 注入）
  String? token;
  String locale = 'zh';
  String region = 'CN';

  void setToken(String? value) => token = value;

  Options _options({bool withToken = true, String? contentType}) {
    final Map<String, dynamic> headers = <String, dynamic>{
      'Accept': 'application/json',
      'X-Locale': locale,
      'X-Region': region,
      'X-App-Ver': Constant.versionName,
      'X-App-Code': '${Constant.versionCode}',
      'X-Platform': 'android',
    };
    if (withToken && token != null && token!.isNotEmpty) {
      headers['Authorization'] = token;
      headers['token'] = token;
    }
    return Options(
      contentType: contentType,
      headers: headers,
    );
  }

  /// 拼接 `fitnessApi/<method>` 路径
  static String path(String method) => '${FitnessApi.ns}$method';

  Future<ApiResult<Map<String, dynamic>>> get(
    String method, {
    Map<String, dynamic>? query,
    bool withToken = true,
  }) =>
      _request(
        () => _dio.get<dynamic>(
          path(method),
          queryParameters: query,
          options: _options(withToken: withToken),
        ),
      );

  Future<ApiResult<Map<String, dynamic>>> post(
    String method, {
    Object? body,
    Map<String, dynamic>? query,
    bool withToken = true,
  }) =>
      _request(
        () => _dio.post<dynamic>(
          path(method),
          data: body,
          queryParameters: query,
          options: _options(withToken: withToken),
        ),
      );

  /// SSE 流式接口（AI 对话 / AI 报告）— 原工程 `sse_client.dart`
  Stream<String> sse(
    String method, {
    Object? body,
    Map<String, dynamic>? query,
  }) async* {
    final Response<ResponseBody> resp = await _dio.post<ResponseBody>(
      path(method),
      data: body,
      queryParameters: query,
      options: _options().copyWith(
        responseType: ResponseType.stream,
        headers: <String, dynamic>{
          ..._options().headers!,
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
      ),
    );
    final ResponseBody rb = resp.data!;
    final Stream<List<int>> stream = rb.stream;
    yield* stream
        .cast<List<int>>()
        .transform(const Utf8LineSplitter())
        .where((String line) => line.startsWith('data:'))
        .map((String line) => line.substring(5).trim())
        .where((String data) => data.isNotEmpty && data != '[DONE]');
  }

  Future<ApiResult<Map<String, dynamic>>> _request(
    Future<Response<dynamic>> Function() run,
  ) async {
    try {
      final Response<dynamic> resp = await run();
      final dynamic data = resp.data;
      if (data is Map<String, dynamic>) {
        return ApiResult<Map<String, dynamic>>.fromJson(
          data,
          (dynamic d) => d is Map<String, dynamic> ? d : <String, dynamic>{},
        );
      }
      return ApiResult<Map<String, dynamic>>(
        code: ApiResult.codeOk,
        msg: 'ok',
        data: <String, dynamic>{'raw': data},
      );
    } on DioException catch (e) {
      return ApiResult<Map<String, dynamic>>.error(
        _describe(e),
        code: e.response?.statusCode ?? -1,
      );
    } catch (e) {
      return ApiResult<Map<String, dynamic>>.error('$e');
    }
  }

  String _describe(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时，请检查网络';
      case DioExceptionType.sendTimeout:
        return '请求超时，请稍后重试';
      case DioExceptionType.receiveTimeout:
        return '响应超时，请稍后重试';
      case DioExceptionType.badCertificate:
        return '证书校验失败';
      case DioExceptionType.badResponse:
        final int? sc = e.response?.statusCode;
        if (sc == 401) return '登录状态已失效，请重新登录';
        if (sc == 500) return '服务器开小差了';
        return '服务异常（$sc）';
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.connectionError:
        return '网络连接失败';
      case DioExceptionType.unknown:
      default:
        return '网络异常，建议关闭VPN保持网络通畅';
    }
  }
}

/// 轻量 UTF-8 行切分（避免引入额外依赖）
class Utf8LineSplitter extends StreamTransformerBase<List<int>, String> {
  const Utf8LineSplitter();

  @override
  Stream<String> bind(Stream<List<int>> stream) async* {
    String buffer = '';
    await for (final List<int> chunk in stream) {
      buffer += String.fromCharCodes(chunk);
      int idx = buffer.indexOf('\n');
      while (idx >= 0) {
        yield buffer.substring(0, idx);
        buffer = buffer.substring(idx + 1);
        idx = buffer.indexOf('\n');
      }
    }
    if (buffer.isNotEmpty) yield buffer;
  }
}
