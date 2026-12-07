import '../local/json_safe.dart';
import '../local/local_store.dart';

/// AI 供应商配置 —— 参考 magpie 的模型接入方式。
///
/// 结论来自 magpie 的本地配置（`~/.cache/magpie/models/opencode-go.json`）：
///
/// ```
/// base : https://opencode.ai/inference/go/openai/v1     (OpenAI 兼容)
///        https://opencode.ai/inference/go/anthropic     (Anthropic 兼容)
/// auth : Authorization: Bearer oc_xxxxxxxx
/// model: deepseek-v4.1-flash / kimi-k3.1-pro / …
/// ```
///
/// 因此本工程的 AI 层按「OpenAI 兼容端点 + Bearer key + model 名」三要素组织，
/// 既能直连 opencode.ai，也能指向 magpie 的本地网关（127.0.0.1:3425），
/// 或任何自建的同构服务。
class AiProvider {
  const AiProvider({
    this.id = '',
    this.name = '',
    this.baseUrl = '',
    this.apiKey = '',
    this.model = '',
    this.systemPrompt = defaultSystemPrompt,
    this.temperature = 0.7,
  });

  /// 供应商标识（opencode-go / magpie-local / custom）
  final String id;

  /// 显示名
  final String name;

  /// OpenAI 兼容端点，例如 `https://opencode.ai/inference/go/openai/v1`
  final String baseUrl;

  /// Bearer token（opencode 的形如 `oc_…`）
  final String apiKey;

  /// 模型 id，例如 `deepseek-v4.1-flash`
  final String model;

  /// 系统提示词
  final String systemPrompt;

  final double temperature;

  static const AiProvider empty = AiProvider();

  /// 默认系统提示词 —— 告诉模型它扮演「食卡卡 AI 健康助理」，
  /// 并且会在 user 消息里收到真实的本地数据摘要。
  static const String defaultSystemPrompt =
      '你是「食卡卡」App 内的 AI 健康助理，专注饮食、运动、断食与体重管理。\n'
      '用户会附上一段以 [本机数据] 开头的真实记录摘要，请结合这些数据回答，'
      '不要编造没有出现的数字。\n'
      '回答使用简体中文，简洁、可执行：先给结论，再给 1~3 条具体建议。'
      '涉及热量时给出数字与单位（kcal），涉及份量时给出克数或常见单位。\n'
      '如果用户只是闲聊，正常回应即可，不要强行推销健康建议。';

  /// 三个内置预设
  static const List<AiProvider> presets = <AiProvider>[
    AiProvider(
      id: 'opencode-go',
      name: 'OpenCode Go',
      baseUrl: 'https://opencode.ai/inference/go/openai/v1',
      model: 'deepseek-v4.1-flash',
    ),
    AiProvider(
      id: 'magpie-local',
      name: 'Magpie 本地网关',
      baseUrl: 'http://127.0.0.1:3425/v1',
      model: 'deepseek-v4.1-flash',
    ),
    AiProvider(
      id: 'custom',
      name: '自定义',
      baseUrl: '',
      model: '',
    ),
  ];

  /// 是否已经具备发起请求的条件
  bool get configured =>
      baseUrl.trim().isNotEmpty &&
      apiKey.trim().isNotEmpty &&
      model.trim().isNotEmpty;

  String get displayName =>
      name.trim().isNotEmpty ? name.trim() : (id.trim().isNotEmpty ? id : '未配置');

  /// 消掉末尾斜杠，避免拼出 `//chat/completions`
  String get normalizedBaseUrl {
    String b = baseUrl.trim();
    while (b.endsWith('/')) {
      b = b.substring(0, b.length - 1);
    }
    return b;
  }

  AiProvider copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? apiKey,
    String? model,
    String? systemPrompt,
    double? temperature,
  }) =>
      AiProvider(
        id: id ?? this.id,
        name: name ?? this.name,
        baseUrl: baseUrl ?? this.baseUrl,
        apiKey: apiKey ?? this.apiKey,
        model: model ?? this.model,
        systemPrompt: systemPrompt ?? this.systemPrompt,
        temperature: temperature ?? this.temperature,
      );

  factory AiProvider.fromJson(Map<String, dynamic> j) => AiProvider(
        id: j.strOf('id'),
        name: j.strOf('name'),
        baseUrl: j.strOf('baseUrl'),
        apiKey: j.strOf('apiKey'),
        model: j.strOf('model'),
        systemPrompt: j.strOf('systemPrompt', defaultSystemPrompt),
        temperature: j.doubleOf('temperature', 0.7),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
        'systemPrompt': systemPrompt,
        'temperature': temperature,
      };

  AiProvider withDefaults() => AiProvider(
        id: id,
        name: name,
        baseUrl: baseUrl.isEmpty ? presets.first.baseUrl : baseUrl,
        apiKey: apiKey,
        model: model.isEmpty ? presets.first.model : model,
        systemPrompt:
            systemPrompt.isEmpty ? defaultSystemPrompt : systemPrompt,
        temperature: temperature,
      );

  // ── 持久化 ────────────────────────────────────────────────

  static const String _scope = 'ai';
  static const String _key = 'provider';

  static AiProvider load() {
    final Map<String, dynamic> j = LocalStore.I.readMap(_scope, _key);
    if (j.isEmpty) return empty;
    return AiProvider.fromJson(j);
  }

  static Future<void> save(AiProvider p) async {
    await LocalStore.I.writeMap(_scope, p.toJson(), _key);
  }

  static Future<void> clear() async => LocalStore.I.remove(_scope, _key);

  @override
  String toString() =>
      'AiProvider($id, ${configured ? "已配置" : "未配置"}, model=$model)';
}

/// 一条对话消息（OpenAI 兼容格式）
class ChatMessage {
  const ChatMessage(this.role, this.content);

  final String role; // system / user / assistant
  final String content;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'role': role,
        'content': content,
      };

  factory ChatMessage.user(String s) => ChatMessage('user', s);
  factory ChatMessage.assistant(String s) => ChatMessage('assistant', s);
  factory ChatMessage.system(String s) => ChatMessage('system', s);
}
