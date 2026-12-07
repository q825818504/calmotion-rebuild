import '../local/json_safe.dart';
import '../local/local_store.dart';

/// 饮食日记 —— 对应原工程 `pages/hot/note/*`。
///
/// 存储：`local.note.list` = [{id,date,title,content,images,createdAt,updatedAt}]
///
/// 图片不入库二进制，只存**文件名**（相对 `<appDocDir>/notes/`），
/// 记录时把用户选的图片复制到该目录，避免相册原文件被删后裂图。
class DiaryNote {
  const DiaryNote({
    this.id = 0,
    this.date = '',
    this.title = '',
    this.content = '',
    this.images = const <String>[],
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  final int id;

  /// yyyy-MM-dd
  final String date;
  final String title;
  final String content;

  /// 相对 `<appDocDir>/notes/` 的文件名
  final List<String> images;

  final int createdAt;
  final int updatedAt;

  bool get isEmpty => title.trim().isEmpty && content.trim().isEmpty && images.isEmpty;

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final String c = content.trim().replaceAll('\n', ' ');
    if (c.isEmpty) return images.isEmpty ? '(空日记)' : '(仅图片)';
    return c.length > 20 ? '${c.substring(0, 20)}…' : c;
  }

  factory DiaryNote.fromJson(Map<String, dynamic> j) => DiaryNote(
        id: j.intOf('id'),
        date: j.strOf('date'),
        title: j.strOf('title'),
        content: j.strOf('content'),
        images: (j['images'] is List)
            ? (j['images'] as List<dynamic>)
                .map((dynamic e) => e.toString())
                .toList()
            : const <String>[],
        createdAt: j.intOf('createdAt'),
        updatedAt: j.intOf('updatedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'title': title,
        'content': content,
        'images': images,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  DiaryNote copyWith({
    String? date,
    String? title,
    String? content,
    List<String>? images,
    int? updatedAt,
  }) =>
      DiaryNote(
        id: id,
        date: date ?? this.date,
        title: title ?? this.title,
        content: content ?? this.content,
        images: images ?? this.images,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  // ── 持久化 ────────────────────────────────────────────────

  static const String _scope = 'note';
  static const String _key = 'list';

  static List<DiaryNote> all() => LocalStore.I
      .readList(_scope, _key)
      .map(DiaryNote.fromJson)
      .toList()
    ..sort((DiaryNote a, DiaryNote b) => b.updatedAt.compareTo(a.updatedAt));

  static Future<DiaryNote> save(DiaryNote n) async {
    final List<Map<String, dynamic>> list = LocalStore.I.readList(_scope, _key);
    final int now = DateTime.now().millisecondsSinceEpoch;
    // 不用时间戳生成 id：DateTime.now() 精度只有毫秒级，
    // 同一毫秒内连续保存两条会拿到相同 id 而互相覆盖。
    int id = n.id;
    if (id == 0) {
      int max = 0;
      for (final Map<String, dynamic> e in list) {
        final int v = e.intOf('id');
        if (v > max) max = v;
      }
      id = max + 1;
    }
    final DiaryNote saved = DiaryNote(
      id: id,
      date: n.date.isEmpty ? _today() : n.date,
      title: n.title,
      content: n.content,
      images: n.images,
      createdAt: n.createdAt == 0 ? now : n.createdAt,
      updatedAt: now,
    );
    list.removeWhere((Map<String, dynamic> e) => e.intOf('id') == id);
    list.add(saved.toJson());
    await LocalStore.I.writeList(_scope, list, _key);
    return saved;
  }

  static Future<void> remove(int id) async {
    final List<Map<String, dynamic>> list = LocalStore.I.readList(_scope, _key)
      ..removeWhere((Map<String, dynamic> e) => e.intOf('id') == id);
    if (list.isEmpty) {
      await LocalStore.I.remove(_scope, _key);
      return;
    }
    await LocalStore.I.writeList(_scope, list, _key);
  }

  /// 按日期倒序分组：`{'2026-12-07': [note1, note2]}`
  static Map<String, List<DiaryNote>> grouped({String query = ''}) {
    final String q = query.trim().toLowerCase();
    final List<DiaryNote> src = all().where((DiaryNote n) {
      if (q.isEmpty) return true;
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.date.contains(q);
    }).toList();
    final Map<String, List<DiaryNote>> out = <String, List<DiaryNote>>{};
    for (final DiaryNote n in src) {
      out.putIfAbsent(n.date, () => <DiaryNote>[]).add(n);
    }
    return out;
  }

  static String _today() {
    final DateTime d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
