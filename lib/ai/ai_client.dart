import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'ai_provider.dart';

/// OpenAI 兼容客户端 —— 直连 opencode.ai，或 magpie 本地网关，或任何同构服务。
///
/// 只依赖三个约定：
/// ```
/// POST {base}/chat/completions    Authorization: Bearer <key>
/// GET  {base}/models             （用于「拉取模型列表」）
/// ```
class AiClient {
  AiClient(this.provider, {Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 90),
              sendTimeout: const Duration(seconds: 20),
              headers: <String, dynamic>{
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              // 让 4xx/5xx 走我们自己的错误分支，而不是抛 DioException
              validateStatus: (int? code) => code != null && code < 500,
            ));

  final AiProvider provider;
  final Dio _dio;

  Options get _auth => Options(headers: <String, dynamic>{
        'Authorization': 'Bearer ${provider.apiKey.trim()}',
      });

  /// 发起一次对话，返回助手回复的纯文本。
  ///
  /// [history] 按时间顺序传入，最后一条应是当前用户消息。
  Future<String> chat(List<ChatMessage> history) async {
    if (!provider.configured) {
      throw const AiException('AI 供应商尚未配置：请填写端点、密钥与模型');
    }
    final String base = provider.normalizedBaseUrl;
    final List<Map<String, dynamic>> msgs = <Map<String, dynamic>>[
      if (provider.systemPrompt.trim().isNotEmpty)
        ChatMessage.system(provider.systemPrompt).toJson(),
      ...history.map((ChatMessage m) => m.toJson()),
    ];

    final Map<String, dynamic> body = <String, dynamic>{
      'model': provider.model.trim(),
      'messages': msgs,
      'stream': false,
      'temperature': provider.temperature,
    };

    try {
      final Response<dynamic> r =
          await _dio.post('$base/chat/completions', data: body, options: _auth);
      return _extract(r);
    } on DioException catch (e) {
      throw AiException(_describeDio(e));
    }
  }

  /// 拉取模型列表（`GET {base}/models`）
  Future<List<String>> models() async {
    if (provider.apiKey.trim().isEmpty) {
      throw const AiException('请先填写 API Key');
    }
    final String base = provider.normalizedBaseUrl;
    if (base.isEmpty) {
      throw const AiException('请先填写端点地址');
    }
    try {
      final Response<dynamic> r = await _dio.get('$base/models', options: _auth);
      final dynamic data = r.data;
      final List<String> out = <String>[];
      dynamic list;
      if (data is Map) list = data['data'] ?? data['models'];
      if (data is List) list = data;
      if (list is List) {
        for (final dynamic item in list) {
          if (item is Map) {
            final String id = (item['id'] ?? item['ID'] ?? item['name'] ?? '')
                .toString();
            if (id.isNotEmpty) out.add(id);
          } else if (item is String) {
            out.add(item);
          }
        }
      }
      return out;
    } on DioException catch (e) {
      throw AiException(_describeDio(e));
    }
  }

  /// 从响应里取正文，兼容几种常见形态
  String _extract(Response<dynamic> r) {
    final int code = r.statusCode ?? 0;
    final dynamic data = r.data;

    if (code >= 400) {
      throw AiException(_errorText(data, code));
    }
    if (data is String) {
      // 有些网关返回 SSE 或纯文本
      final String s = _fromSse(data);
      if (s.isNotEmpty) return s;
      return data;
    }
    if (data is Map) {
      final dynamic choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final dynamic first = choices.first;
        if (first is Map) {
          final dynamic msg = first['message'];
          if (msg is Map) {
            final dynamic c = msg['content'];
            if (c is String && c.isNotEmpty) return c;
            if (c is List) {
              // 部分网关把 content 拆成 [ {type:text, text:...} ]
              final StringBuffer sb = StringBuffer();
              for (final dynamic seg in c) {
                if (seg is Map && seg['text'] != null) {
                  sb.write(seg['text']);
                }
              }
              if (sb.isNotEmpty) return sb.toString();
            }
          }
          final dynamic t = first['text'];
          if (t is String && t.isNotEmpty) return t;
        } else if (first is String) {
          return first;
        }
      }
      // Anthropic 风格
      final dynamic content = data['content'];
      if (content is List) {
        final StringBuffer sb = StringBuffer();
        for (final dynamic seg in content) {
          if (seg is Map && seg['text'] != null) sb.write(seg['text']);
        }
        if (sb.isNotEmpty) return sb.toString();
      }
      final dynamic err = data['error'];
      if (err != null) throw AiException(_errorText(data, code));
    }
    throw const AiException('响应里没有找到回复正文');
  }

  /// 若返回的是 SSE（`data: {...}` 多行），拼出完整正文
  String _fromSse(String raw) {
    if (!raw.trimLeft().startsWith('data:')) return '';
    final StringBuffer sb = StringBuffer();
    for (final String line in raw.split('\n')) {
      final String t = line.trim();
      if (!t.startsWith('data:')) continue;
      final String payload = t.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      try {
        final dynamic j = jsonDecode(payload);
        if (j is Map) {
          final dynamic ch = j['choices'];
          if (ch is List && ch.isNotEmpty) {
            final dynamic d = ch.first['delta'] ?? ch.first['message'];
            if (d is Map && d['content'] is String) {
              sb.write(d['content'] as String);
            }
          }
        }
      } catch (_) {
        // 忽略无法解析的行
      }
    }
    return sb.toString();
  }

  String _errorText(dynamic data, int code) {
    if (data is Map) {
      final dynamic e = data['error'];
      if (e is Map && e['message'] != null) {
        return 'HTTP $code：${e["message"]}';
      }
      if (data['message'] != null) return 'HTTP $code：${data["message"]}';
      if (e is String) return 'HTTP $code：$e';
    }
    if (data is String && data.trim().isNotEmpty) {
      return 'HTTP $code：${data.trim().substring(0, data.trim().length.clamp(0, 200))}';
    }
    return 'HTTP $code';
  }

  String _describeDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
        return '连接超时：请检查端点地址与网络';
      case DioExceptionType.receiveTimeout:
        return '响应超时：模型可能正在排队，稍后再试';
      case DioExceptionType.badCertificate:
        return '证书校验失败：端点使用了自签名证书';
      case DioExceptionType.connectionError:
        return '无法连接：请检查端点地址、网络或代理';
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
      default:
        return '请求失败：${e.message ?? e.error ?? "未知错误"}';
    }
  }
}

/// AI 层统一异常 —— UI 直接展示 message
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}
