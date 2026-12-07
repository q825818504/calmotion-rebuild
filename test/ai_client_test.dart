import 'package:calmotion/ai/ai_client.dart';
import 'package:calmotion/ai/ai_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// OpenCode Go 的接入要求（非标准 OpenAI 行为）。
///
/// 官方文档 <https://opencode.ai/docs/console/go/#where-can-i-use-it>：
/// 1. 客户端要用**自己的 User-Agent**，不能用通用 SDK/HTTP 库名
/// 2. 每个对话要带**稳定的** `x-opencode-session`
///
/// 实测：不带该头时服务端返回
/// `HTTP 400 {"type":"MissingSessionID","message":"Request is missing
/// x-opencode-session and cannot be routed efficiently."}`
void main() {
  group('客户端自报身份', () {
    test('User-Agent 是自有标识，不是 SDK 名', () {
      final String ua = AiClient.userAgent;
      expect(ua, contains('calmotion'));
      expect(ua, contains('/'));
      expect(ua.toLowerCase(), isNot(contains('dio')));
      expect(ua.toLowerCase(), isNot(contains('dart')));
    });

    test('User-Agent 带版本号（形如 name/1.1.0）', () {
      final List<String> parts = AiClient.userAgent.split('/');
      expect(parts.length, 2);
      expect(parts[1].trim(), isNotEmpty);
    });
  });

  group('哪些端点需要 session 头', () {
    // _isOpencode 是私有的，用同一套判定逻辑（baseUrl 含 opencode.ai）
    bool needsSession(String baseUrl) => baseUrl.contains('opencode.ai');

    test('opencode.ai 的端点需要', () {
      expect(needsSession('https://opencode.ai/inference/go/openai/v1'), isTrue);
      expect(needsSession('https://opencode.ai/inference/go/anthropic'), isTrue);
    });

    test('本地网关与自建端点不需要', () {
      expect(needsSession('http://127.0.0.1:3425/v1'), isFalse);
      expect(needsSession('https://api.example.com/v1'), isFalse);
    });
  });

  group('预设端点覆盖', () {
    test('OpenCode Go 预设用的是 go/openai/v1 路径', () {
      final AiProvider oc =
          AiProvider.presets.firstWhere((AiProvider p) => p.id == 'opencode-go');
      expect(oc.baseUrl, contains('/inference/go/openai/v1'));
      expect(oc.baseUrl, endsWith('/v1'));
    });

    test('Magpie 预设是本地网关', () {
      final AiProvider m = AiProvider.presets
          .firstWhere((AiProvider p) => p.id == 'magpie-local');
      expect(m.baseUrl, contains('127.0.0.1'));
    });
  });
}
