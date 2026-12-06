/// AI 回复的分区模型 —— 对应原工程
/// `package:fitness/pages/aiAgent/models/ai_models.dart` + `ai_result.dart`。
///
/// 原应用的 AI 回复不是纯文本，而是若干**可渲染分区**：
/// `text`（正文）/ `thought`（思考步骤）/ `card`（结构化卡片）/ `url`（外链）/ `action`（快捷动作）。
/// 服务端以 SSE 增量推送，客户端按 `part` 拼装后交给 `AiPartRegistry` 分派渲染。
library;

/// 分区类型
enum AiPartType { text, thought, card, url, action }

/// 卡片种类（对应原工程 `widgets/cards/*`）
enum AiCardKind { food, sport, body, fasting, targets, health, unknown }

/// 分区基类
abstract class AiPart {
  const AiPart();

  AiPartType get type;

  /// 唯一标识（SSE 增量合并时按 id 定位）
  String get id => runtimeType.toString();
}

/// 正文分区
class AiTextPart extends AiPart {
  const AiTextPart(this.text);

  final String text;

  @override
  AiPartType get type => AiPartType.text;
}

/// 思考步骤分区（对应 `ai_thought_steps.dart`）
class AiThoughtPart extends AiPart {
  const AiThoughtPart({required this.steps, this.elapsedMs = 0});

  /// 逐步展开的思考条目
  final List<String> steps;

  /// 已完成耗时（毫秒），0 表示进行中
  final int elapsedMs;

  bool get running => elapsedMs <= 0;

  @override
  AiPartType get type => AiPartType.thought;
}

/// 外链分区（对应 `cards/url_card.dart`）
class AiUrlPart extends AiPart {
  const AiUrlPart({required this.title, required this.url, this.desc = ''});

  final String title;
  final String url;
  final String desc;

  @override
  AiPartType get type => AiPartType.url;
}

/// 快捷动作分区
class AiActionPart extends AiPart {
  const AiActionPart({required this.label, required this.action});

  final String label;

  /// 动作标识，由页面决定如何响应（如 `add_food` / `open_report`）
  final String action;

  @override
  AiPartType get type => AiPartType.action;
}

/// 结构化卡片分区
class AiCardPart extends AiPart {
  const AiCardPart(this.data);

  final AiCardData data;

  @override
  AiPartType get type => AiPartType.card;
}

/// 卡片数据：kind + 标题 + 键值行 + 可选脚注
///
/// 之所以用通用的 `rows` 而不是每种卡片一个强类型类，是为了复刻原工程
/// `ai_part_registry` 的扩展方式：新增卡片只注册一个 builder，不动消息流。
class AiCardData {
  const AiCardData({
    required this.kind,
    required this.title,
    this.rows = const <AiCardRow>[],
    this.footer = '',
    this.icon,
    this.accent,
  });

  final AiCardKind kind;
  final String title;
  final List<AiCardRow> rows;
  final String footer;

  /// 由卡片 builder 决定图标与主色（见 `ai_part_registry.dart`）
  final String? icon;
  final int? accent;

  factory AiCardData.fromJson(Map<String, dynamic> j) {
    final String kindRaw = (j['cardType'] ?? j['type'] ?? '').toString();
    return AiCardData(
      kind: switch (kindRaw) {
        'food' || 'food_record' => AiCardKind.food,
        'sport' || 'sport_record' => AiCardKind.sport,
        'body' || 'body_record' => AiCardKind.body,
        'fasting' || 'fasting_plan' => AiCardKind.fasting,
        'targets' || 'target' => AiCardKind.targets,
        'health' || 'health_analyse' => AiCardKind.health,
        _ => AiCardKind.unknown,
      },
      title: (j['title'] ?? '').toString(),
      rows: (j['rows'] is List)
          ? (j['rows'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map(AiCardRow.fromJson)
              .toList()
          : const <AiCardRow>[],
      footer: (j['footer'] ?? '').toString(),
      icon: j['icon']?.toString(),
      accent: j['accent'] is int ? j['accent'] as int : null,
    );
  }
}

/// 卡片中的一行指标
class AiCardRow {
  const AiCardRow({
    required this.label,
    required this.value,
    this.unit = '',
    this.emphasized = false,
  });

  final String label;
  final String value;
  final String unit;

  /// 是否强调（主色 + 加粗）
  final bool emphasized;

  factory AiCardRow.fromJson(Map<String, dynamic> j) => AiCardRow(
        label: (j['label'] ?? '').toString(),
        value: (j['value'] ?? '').toString(),
        unit: (j['unit'] ?? '').toString(),
        emphasized: j['emphasis'] == true,
      );
}

/// 一条 AI 消息 = 若干分区
class AiMessage {
  AiMessage({
    required this.id,
    required this.fromUser,
    List<AiPart>? parts,
    this.pending = false,
  }) : parts = parts ?? <AiPart>[];

  final int id;
  final bool fromUser;
  final List<AiPart> parts;

  /// 正在流式接收（显示打字动效）
  bool pending;

  /// 纯文本拼接（用于复制 / 分享）
  String get plainText =>
      parts.whereType<AiTextPart>().map((AiTextPart p) => p.text).join('\n');
}

// ── 序列化（本地会话持久化） ─────────────────────────────────
//
// 本地版把对话历史存在 `local.ai.history`，退出 App 后重新打开仍在。
// 只持久化"已完成"的消息；pending 状态不落盘（恢复后一律视为完成）。

extension AiPartCodec on AiPart {
  Map<String, dynamic> toJson() {
    switch (type) {
      case AiPartType.text:
        return <String, dynamic>{
          't': 'text',
          'text': (this as AiTextPart).text
        };
      case AiPartType.thought:
        final AiThoughtPart p = this as AiThoughtPart;
        return <String, dynamic>{
          't': 'thought',
          'steps': p.steps,
          'elapsedMs': p.elapsedMs,
        };
      case AiPartType.card:
        return <String, dynamic>{
          't': 'card',
          'data': (this as AiCardPart).data.toJson(),
        };
      case AiPartType.url:
        final AiUrlPart p = this as AiUrlPart;
        return <String, dynamic>{
          't': 'url',
          'title': p.title,
          'url': p.url,
          'desc': p.desc,
        };
      case AiPartType.action:
        final AiActionPart p = this as AiActionPart;
        return <String, dynamic>{
          't': 'action',
          'label': p.label,
          'action': p.action,
        };
    }
  }
}

extension AiCardDataCodec on AiCardData {
  /// 固定 wire 字符串 —— 不用 `enum.name`，避免将来改枚举名导致旧存档读不回
  static String kindToWire(AiCardKind k) => switch (k) {
        AiCardKind.food => 'food',
        AiCardKind.sport => 'sport',
        AiCardKind.body => 'body',
        AiCardKind.fasting => 'fasting',
        AiCardKind.targets => 'targets',
        AiCardKind.health => 'health',
        AiCardKind.unknown => 'unknown',
      };

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cardType': kindToWire(kind),
        'title': title,
        'rows': rows
            .map((AiCardRow r) => <String, dynamic>{
                  'label': r.label,
                  'value': r.value,
                  'unit': r.unit,
                  'emphasis': r.emphasized,
                })
            .toList(),
        'footer': footer,
      };
}

AiPart? aiPartFromJson(Map<String, dynamic> j) {
  switch (j['t']) {
    case 'text':
      return AiTextPart((j['text'] ?? '').toString());
    case 'thought':
      final dynamic steps = j['steps'];
      return AiThoughtPart(
        steps: steps is List
            ? steps.map((dynamic e) => e.toString()).toList()
            : const <String>[],
        elapsedMs: (j['elapsedMs'] as num?)?.toInt() ?? 0,
      );
    case 'card':
      final dynamic d = j['data'];
      if (d is! Map<String, dynamic>) return null;
      return AiCardPart(AiCardData.fromJson(d));
    case 'url':
      return AiUrlPart(
        title: (j['title'] ?? '').toString(),
        url: (j['url'] ?? '').toString(),
        desc: (j['desc'] ?? '').toString(),
      );
    case 'action':
      return AiActionPart(
        label: (j['label'] ?? '').toString(),
        action: (j['action'] ?? '').toString(),
      );
  }
  return null;
}

extension AiMessageCodec on AiMessage {
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'fromUser': fromUser,
        'parts': parts.map((AiPart p) => p.toJson()).toList(),
      };
}

AiMessage? aiMessageFromJson(Map<String, dynamic> j) {
  final dynamic parts = j['parts'];
  final List<AiPart> list = <AiPart>[];
  if (parts is List) {
    for (final dynamic e in parts) {
      if (e is Map<String, dynamic>) {
        final AiPart? p = aiPartFromJson(e);
        if (p != null) list.add(p);
      }
    }
  }
  if (list.isEmpty) return null;
  return AiMessage(
    id: (j['id'] as num?)?.toInt() ?? 0,
    fromUser: j['fromUser'] == true,
    parts: list,
  );
}
