import 'package:calmotion/ai/ai_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// AI 供应商配置的纯逻辑（不发起网络请求）。
///
/// 接入规格来自 magpie 的 `~/.cache/magpie/models/opencode-go.json`：
///   base  https://opencode.ai/inference/go/openai/v1
///   auth  Authorization: Bearer oc_…
///   model deepseek-v4.1-flash / kimi-k3.1-pro / …
void main() {
  group('configured 判定', () {
    test('三项齐全才算配置完成', () {
      const AiProvider p = AiProvider(
        baseUrl: 'https://opencode.ai/inference/go/openai/v1',
        apiKey: 'oc_test',
        model: 'deepseek-v4.1-flash',
      );
      expect(p.configured, isTrue);
    });

    test('缺任何一项都不算', () {
      expect(
        const AiProvider(baseUrl: 'x', model: 'm').configured,
        isFalse,
        reason: '缺 key',
      );
      expect(
        const AiProvider(apiKey: 'k', model: 'm').configured,
        isFalse,
        reason: '缺 baseUrl',
      );
      expect(
        const AiProvider(baseUrl: 'x', apiKey: 'k').configured,
        isFalse,
        reason: '缺 model',
      );
    });

    test('只有空格也算未配置', () {
      const AiProvider p = AiProvider(baseUrl: '  ', apiKey: ' ', model: '\t');
      expect(p.configured, isFalse);
    });
  });

  group('URL 归一化', () {
    test('去掉末尾斜杠，避免 //chat/completions', () {
      const AiProvider p = AiProvider(
        baseUrl: 'https://opencode.ai/inference/go/openai/v1///',
      );
      expect(p.normalizedBaseUrl,
          'https://opencode.ai/inference/go/openai/v1');
    });

    test('没有斜杠时原样返回', () {
      const AiProvider p = AiProvider(baseUrl: 'http://127.0.0.1:3425/v1');
      expect(p.normalizedBaseUrl, 'http://127.0.0.1:3425/v1');
    });
  });

  group('预设', () {
    test('三个预设：OpenCode Go / Magpie 本地 / 自定义', () {
      expect(AiProvider.presets.length, 3);
      final AiProvider oc = AiProvider.presets.first;
      expect(oc.id, 'opencode-go');
      expect(oc.baseUrl, 'https://opencode.ai/inference/go/openai/v1');
      expect(oc.model, 'deepseek-v4.1-flash');
    });

    test('Magpie 本地网关指向 127.0.0.1:3425', () {
      final AiProvider m =
          AiProvider.presets.firstWhere((AiProvider p) => p.id == 'magpie-local');
      expect(m.baseUrl, contains('127.0.0.1:3425'));
    });
  });

  group('序列化往返', () {
    test('toJson → fromJson 字段不丢', () {
      const AiProvider a = AiProvider(
        id: 'opencode-go',
        name: 'OpenCode Go',
        baseUrl: 'https://opencode.ai/inference/go/openai/v1',
        apiKey: 'oc_abc123',
        model: 'kimi-k3.1-pro',
        systemPrompt: '自定义提示词',
        temperature: 0.3,
      );
      final AiProvider b = AiProvider.fromJson(a.toJson());
      expect(b.id, a.id);
      expect(b.name, a.name);
      expect(b.baseUrl, a.baseUrl);
      expect(b.apiKey, a.apiKey);
      expect(b.model, a.model);
      expect(b.systemPrompt, a.systemPrompt);
      expect(b.temperature, a.temperature);
    });

    test('空 JSON 得到默认系统提示词', () {
      final AiProvider p = AiProvider.fromJson(<String, dynamic>{});
      expect(p.systemPrompt, AiProvider.defaultSystemPrompt);
      expect(p.temperature, 0.7);
      expect(p.configured, isFalse);
    });
  });

  group('withDefaults 与显示名', () {
    test('空字段会被填上首个预设', () {
      final AiProvider p = const AiProvider().withDefaults();
      expect(p.baseUrl, AiProvider.presets.first.baseUrl);
      expect(p.model, AiProvider.presets.first.model);
      expect(p.systemPrompt, AiProvider.defaultSystemPrompt);
    });

    test('displayName 回退顺序：name → id → 未配置', () {
      expect(const AiProvider(name: 'A', id: 'x').displayName, 'A');
      expect(const AiProvider(id: 'x').displayName, 'x');
      expect(const AiProvider().displayName, '未配置');
    });
  });

  group('ChatMessage', () {
    Map<String, dynamic> asMap(Object o) => o as Map<String, dynamic>;

    test('三种角色的 toJson', () {
      expect(asMap(ChatMessage.user('hi').toJson()),
          <String, dynamic>{'role': 'user', 'content': 'hi'});
      expect(asMap(ChatMessage.assistant('ok').toJson())['role'], 'assistant');
      expect(asMap(ChatMessage.system('sys').toJson())['role'], 'system');
    });

    test('带图消息转成 OpenAI 多模态格式', () {
      final Map<String, dynamic> m =
          asMap(ChatMessage.image('看图', 'AAAA').toJson());
      expect(m['role'], 'user');
      final List<dynamic> content = m['content'] as List<dynamic>;
      expect(content.length, 2);
      expect(asMap(content[0])['type'], 'text');
      expect(asMap(content[1])['type'], 'image_url');
      final Map<String, dynamic> url =
          asMap(asMap(content[1])['image_url']);
      expect(url['url'], startsWith('data:image/jpeg;base64,'));
    });

    test('无图消息保持纯字符串 content', () {
      final Map<String, dynamic> m = asMap(ChatMessage.user('纯文本').toJson());
      expect(m['content'], isA<String>());
      expect(m['content'], '纯文本');
    });
  });
}
