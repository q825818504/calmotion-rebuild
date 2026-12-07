import 'package:calmotion/ai/ai_provider.dart';
import 'package:calmotion/local/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 供应商配置的持久化往返 —— 对应「填完配置但对话仍走本地规则」这类问题。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStore.init();
  });

  test('未保存时 load 返回空配置', () {
    final AiProvider p = AiProvider.load();
    expect(p.configured, isFalse);
    expect(p.baseUrl, isEmpty);
  });

  test('保存后 load 能读回全部字段且 configured 为真', () async {
    const AiProvider src = AiProvider(
      id: 'opencode-go',
      name: 'OpenCode Go',
      baseUrl: 'https://opencode.ai/inference/go/openai/v1',
      apiKey: 'oc_abcdef',
      model: 'deepseek-v4.1-flash',
      systemPrompt: '自定义提示',
      temperature: 0.5,
    );
    await AiProvider.save(src);

    final AiProvider back = AiProvider.load();
    expect(back.configured, isTrue, reason: '三项齐全应判定为已配置');
    expect(back.id, 'opencode-go');
    expect(back.baseUrl, src.baseUrl);
    expect(back.apiKey, 'oc_abcdef');
    expect(back.model, 'deepseek-v4.1-flash');
    expect(back.systemPrompt, '自定义提示');
    expect(back.temperature, 0.5);
  });

  test('保存后立刻读到，不需要重启', () async {
    await AiProvider.save(const AiProvider(
      baseUrl: 'http://127.0.0.1:3425/v1',
      apiKey: 'k',
      model: 'm',
    ));
    expect(AiProvider.load().configured, isTrue);
  });

  test('clear 之后回到未配置', () async {
    await AiProvider.save(const AiProvider(
      baseUrl: 'https://x/v1',
      apiKey: 'k',
      model: 'm',
    ));
    expect(AiProvider.load().configured, isTrue);
    await AiProvider.clear();
    expect(AiProvider.load().configured, isFalse);
  });

  test('key 前后空格会被 configured 判为可用（实际请求时再 trim）', () async {
    await AiProvider.save(const AiProvider(
      baseUrl: ' https://x/v1 ',
      apiKey: '  k  ',
      model: ' m ',
    ));
    final AiProvider back = AiProvider.load();
    expect(back.configured, isTrue);
    expect(back.normalizedBaseUrl, 'https://x/v1');
  });
}
