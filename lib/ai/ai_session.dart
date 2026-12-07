import '../local/json_safe.dart';
import '../local/local_store.dart';

/// AI 会话 —— 对应原工程 `pages/aiAgent/widgets/ai_side_conversation_list.dart`。
///
/// 存储结构：
/// ```
/// local.ai.sessions  = [ {id,title,createdAt,updatedAt,messages:[…]}, … ]
/// local.ai.current   = "<当前会话 id>"
/// ```
///
/// 兼容旧版：早期只有一条对话存在 `local.ai.history`，
/// [migrateLegacy] 会把它包成「默认会话」，历史不丢。
class AiSession {
  const AiSession({
    required this.id,
    this.title = '新对话',
    this.createdAt = 0,
    this.updatedAt = 0,
    this.messages = const <Map<String, dynamic>>[],
  });

  final String id;
  final String title;
  final int createdAt;
  final int updatedAt;

  /// 直接存 `AiMessage.toJson()`，避免重复建模
  final List<Map<String, dynamic>> messages;

  int get count => messages.length;

  bool get isEmpty => messages.isEmpty;

  factory AiSession.fromJson(Map<String, dynamic> j) => AiSession(
        id: j.strOf('id'),
        title: j.strOf('title', '新对话'),
        createdAt: j.intOf('createdAt'),
        updatedAt: j.intOf('updatedAt'),
        messages: j.listOf<Map<String, dynamic>>('messages',
            (Map<String, dynamic> e) => e),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'messages': messages,
      };

  AiSession copyWith({
    String? title,
    int? updatedAt,
    List<Map<String, dynamic>>? messages,
  }) =>
      AiSession(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        messages: messages ?? this.messages,
      );

  /// 从第一条用户消息里取一个标题
  static String titleFrom(List<Map<String, dynamic>> messages) {
    for (final Map<String, dynamic> m in messages) {
      if (m['fromUser'] != true) continue;
      final dynamic parts = m['parts'];
      if (parts is! List) continue;
      for (final dynamic p in parts) {
        if (p is Map && p['t'] == 'text') {
          String t = (p['text'] ?? '').toString().trim();
          if (t.isEmpty) continue;
          t = t.replaceAll('\n', ' ');
          if (t.length > 18) t = '${t.substring(0, 18)}…';
          return t;
        }
      }
    }
    return '新对话';
  }

  // ── 持久化 ────────────────────────────────────────────────

  static const String _scope = 'ai';
  static const String _listKey = 'sessions';
  static const String _curKey = 'current';
  static const String _legacyKey = 'history';

  static List<AiSession> all() => LocalStore.I
      .readList(_scope, _listKey)
      .map(AiSession.fromJson)
      .toList()
    ..sort((AiSession a, AiSession b) =>
        b.updatedAt.compareTo(a.updatedAt));

  static String currentId() {
    final Map<String, dynamic> m = LocalStore.I.readMap(_scope, _curKey);
    return (m['v'] ?? '').toString();
  }

  static AiSession? current() {
    final String id = currentId();
    final List<AiSession> list = all();
    if (id.isNotEmpty) {
      for (final AiSession s in list) {
        if (s.id == id) return s;
      }
    }
    return list.isEmpty ? null : list.first;
  }

  static Future<void> save(AiSession s) async {
    final List<Map<String, dynamic>> list = LocalStore.I
        .readList(_scope, _listKey)
        .map((Map<String, dynamic> e) =>
            e.strOf('id') == s.id ? s.toJson() : e)
        .toList();
    if (!list.any((Map<String, dynamic> e) => e.strOf('id') == s.id)) {
      list.add(s.toJson());
    }
    await LocalStore.I.writeList(_scope, list, _listKey);
  }

  static Future<void> setCurrent(String id) async {
    await LocalStore.I.writeMap(_scope, <String, dynamic>{'v': id}, _curKey);
  }

  static Future<void> remove(String id) async {
    final List<Map<String, dynamic>> list = LocalStore.I
        .readList(_scope, _listKey)
        .where((Map<String, dynamic> e) => e.strOf('id') != id)
        .toList();
    if (list.isEmpty) {
      await LocalStore.I.remove(_scope, _listKey);
    } else {
      await LocalStore.I.writeList(_scope, list, _listKey);
    }
    if (currentId() == id) {
      final List<AiSession> rest = all();
      await setCurrent(rest.isEmpty ? '' : rest.first.id);
    }
  }

  /// 新建一个空会话并设为当前
  static Future<AiSession> create({String title = '新对话'}) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final AiSession s = AiSession(
      id: 's$now',
      title: title,
      createdAt: now,
      updatedAt: now,
    );
    await save(s);
    await setCurrent(s.id);
    return s;
  }

  /// 把早期 `local.ai.history` 迁移成默认会话（只跑一次）
  static Future<void> migrateLegacy() async {
    final List<Map<String, dynamic>> existing =
        LocalStore.I.readList(_scope, _listKey);
    if (existing.isNotEmpty) return;
    final List<Map<String, dynamic>> legacy =
        LocalStore.I.readList(_scope, _legacyKey);
    if (legacy.isEmpty) return;
    final int now = DateTime.now().millisecondsSinceEpoch;
    final AiSession s = AiSession(
      id: 'legacy',
      title: titleFrom(legacy),
      createdAt: now,
      updatedAt: now,
      messages: legacy,
    );
    await save(s);
    await setCurrent(s.id);
    await LocalStore.I.remove(_scope, _legacyKey);
  }
}
