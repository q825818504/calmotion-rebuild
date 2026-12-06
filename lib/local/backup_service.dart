import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'local_store.dart';

/// 备份服务 —— 本地无限制版的"数据保险"。
///
/// 本地版没有云端同步，换机/重装会丢数据，因此提供两条互不依赖的通道：
/// 1. **文件**：导出到应用文档目录下的 `calmotion-backup-<时间>.json`
/// 2. **剪贴板**：整段 JSON 复制/粘贴，零依赖兜底
///
/// 导出格式：
/// ```json
/// {
///   "app": "calmotion",
///   "version": 1,
///   "exportedAt": "2026-12-06T22:00:00.000",
///   "count": 12,
///   "data": { "profile": "{...}", "diary.2026-12-06": "[...]" }
/// }
/// ```
class BackupService {
  BackupService._();

  static const String _appTag = 'calmotion';
  static const int _formatVersion = 1;

  static LocalStore get _s => LocalStore.I;

  // ── 导出 ────────────────────────────────────────────────────

  static Map<String, dynamic> buildPayload() {
    final Map<String, String> data = _s.dumpAll();
    return <String, dynamic>{
      'app': _appTag,
      'version': _formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'count': data.length,
      'data': data,
    };
  }

  static String buildJson({bool pretty = true}) {
    final Map<String, dynamic> payload = buildPayload();
    return pretty
        ? const JsonEncoder.withIndent('  ').convert(payload)
        : jsonEncode(payload);
  }

  /// 写入应用文档目录，返回文件路径
  static Future<String> exportToFile() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final DateTime now = DateTime.now();
    final String stamp = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final String path = p.join(dir.path, 'calmotion-backup-$stamp.json');
    final File f = File(path);
    await f.writeAsString(buildJson(), flush: true);
    return path;
  }

  /// 复制到剪贴板
  static Future<void> exportToClipboard() =>
      Clipboard.setData(ClipboardData(text: buildJson(pretty: false)));

  // ── 导入 ────────────────────────────────────────────────────

  /// 解析并校验备份文本
  static BackupParseResult parse(String text) {
    final String t = text.trim();
    if (t.isEmpty) {
      return const BackupParseResult(error: '内容为空');
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(t);
    } catch (_) {
      return const BackupParseResult(error: '不是合法的 JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      return const BackupParseResult(error: '顶层结构不是对象');
    }
    if (decoded['app'] != _appTag) {
      return const BackupParseResult(error: '不是本应用的备份文件');
    }
    final dynamic version = decoded['version'];
    if (version is! int || version > _formatVersion) {
      return const BackupParseResult(error: '备份版本过新，请升级应用');
    }
    final dynamic data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      return const BackupParseResult(error: '缺少 data 字段');
    }
    final Map<String, dynamic> clean = <String, dynamic>{};
    data.forEach((String k, dynamic v) {
      if (k.startsWith('local.')) {
        clean[k.substring(6)] = v;
      } else {
        clean[k] = v;
      }
    });
    return BackupParseResult(
      data: clean,
      exportedAt: (decoded['exportedAt'] ?? '').toString(),
    );
  }

  /// 从文本恢复
  ///
  /// - `merge: false`（默认）覆盖式：先清空 `local.*` 再写回
  /// - `merge: true` 合并式：与现有数据取并集，适合旧机 → 新机迁移
  static Future<int> restoreFromText(String text, {bool merge = false}) async {
    final BackupParseResult r = parse(text);
    if (!r.ok) throw FormatException(r.error);
    if (!merge) return _s.restoreAll(r.data);
    return _mergeInto(r.data);
  }

  // ── 合并式恢复 ──────────────────────────────────────────────

  static Future<int> _mergeInto(Map<String, dynamic> incoming) async {
    int written = 0;

    // 档案：本机已有则保留（不拿旧机覆盖新机的身高体重）
    final dynamic profile = incoming['profile'];
    if (profile != null && _s.rawByKey('profile') == null) {
      await _s.setByKey('profile', profile.toString());
      written++;
    }

    for (final MapEntry<String, dynamic> e in incoming.entries) {
      final String k = e.key;
      final String v = e.value?.toString() ?? '';
      if (v.isEmpty) continue;
      if (k == 'profile') continue;
      if (k.startsWith('meta.')) continue;
      // 对话历史不合并，避免两边的会话串在一起
      if (k.startsWith('ai.')) continue;

      if (k.startsWith('diary.')) {
        written += await _mergeListOfRecords(k, v);
      } else if (k.startsWith('body.')) {
        written += await _mergeListOfBody(k, v);
      } else {
        // water.<date> / fasting.<date> / fasting.state
        final String? existing = _s.rawByKey(k);
        if (existing == null) {
          await _s.setByKey(k, v);
          written++;
        } else if (_scalarOf(v) > _scalarOf(existing)) {
          // 同一天取较大值（喝水更多 / 断食更久）
          await _s.setByKey(k, v);
          written++;
        }
      }
    }
    return written;
  }

  /// 取 JSON 里的数值（`{"ml":900}` / `{"hours":2}` / 裸数字）
  static double _scalarOf(String raw) {
    try {
      final dynamic d = jsonDecode(raw);
      if (d is Map) {
        for (final String key in <String>['ml', 'hours']) {
          final dynamic v = d[key];
          if (v is num) return v.toDouble();
        }
        return 0;
      }
      if (d is num) return d.toDouble();
    } catch (_) {
      // ignore
    }
    return 0;
  }

  /// 合并某天的饮食/运动记录（按 id 去重，两边都保留）
  static Future<int> _mergeListOfRecords(String key, String incoming) async {
    final String? existing = _s.rawByKey(key);
    if (existing == null) {
      await _s.setByKey(key, incoming);
      return 1;
    }
    try {
      final dynamic a = jsonDecode(existing);
      final dynamic b = jsonDecode(incoming);
      if (a is! List || b is! List) return 0;
      final Map<String, Map<String, dynamic>> map =
          <String, Map<String, dynamic>>{};
      for (final dynamic e in a) {
        if (e is Map<String, dynamic>) {
          map[(e['id'] ?? '').toString()] = e;
        }
      }
      for (final dynamic e in b) {
        if (e is Map<String, dynamic>) {
          final String id = (e['id'] ?? '').toString();
          map.putIfAbsent(id, () => e);
        }
      }
      final List<Map<String, dynamic>> merged;
      if (map.isEmpty) {
        merged = <Map<String, dynamic>>[];
      } else {
        merged = map.values.toList()
          ..sort((Map<String, dynamic> x, Map<String, dynamic> y) =>
              (x['eatTime'] ?? '')
                  .toString()
                  .compareTo((y['eatTime'] ?? '').toString()));
      }
      await _s.setByKey(key, jsonEncode(merged));
      return 1;
    } catch (_) {
      return 0;
    }
  }

  /// 合并体重记录（按 recordDate 去重）
  static Future<int> _mergeListOfBody(String key, String incoming) async {
    final String? existing = _s.rawByKey(key);
    if (existing == null) {
      await _s.setByKey(key, incoming);
      return 1;
    }
    try {
      final dynamic a = jsonDecode(existing);
      final dynamic b = jsonDecode(incoming);
      if (a is! List || b is! List) return 0;
      if (key != 'body.records') {
        await _s.setByKey(key, incoming);
        return 1;
      }
      final Map<String, Map<String, dynamic>> map =
          <String, Map<String, dynamic>>{};
      for (final dynamic e in a) {
        if (e is Map<String, dynamic>) {
          map[(e['recordDate'] ?? '').toString()] = e;
        }
      }
      // 备份里的同一天记录优先（用户主动导入的意图更强）
      for (final dynamic e in b) {
        if (e is Map<String, dynamic>) {
          map[(e['recordDate'] ?? '').toString()] = e;
        }
      }
      final List<Map<String, dynamic>> merged = map.values.toList()
        ..sort((Map<String, dynamic> x, Map<String, dynamic> y) =>
            (x['recordDate'] ?? '')
                .toString()
                .compareTo((y['recordDate'] ?? '').toString()));
      await _s.setByKey(key, jsonEncode(merged));
      return 1;
    } catch (_) {
      return 0;
    }
  }

  /// 从剪贴板恢复
  static Future<int> restoreFromClipboard({bool merge = false}) async {
    final ClipboardData? d = await Clipboard.getData(Clipboard.kTextPlain);
    final String? text = d?.text;
    if (text == null || text.isEmpty) {
      throw const FormatException('剪贴板里没有文本');
    }
    return restoreFromText(text, merge: merge);
  }

  /// 备份文件列表（按时间倒序）
  static Future<List<File>> listBackups() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    if (!dir.existsSync()) return <File>[];
    final List<File> files = dir
        .listSync()
        .whereType<File>()
        .where((File f) =>
            p.basename(f.path).startsWith('calmotion-backup-') &&
            f.path.endsWith('.json'))
        .toList();
    files.sort((File a, File b) =>
        b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  static Future<int> restoreFromFile(File f, {bool merge = false}) async {
    final String text = await f.readAsString();
    return restoreFromText(text, merge: merge);
  }

  /// 当前数据规模摘要
  static Map<String, int> summary() {
    final List<String> keys = _s.keys;
    int diary = 0, water = 0, fasting = 0, body = 0, other = 0;
    for (final String k in keys) {
      if (k.startsWith('diary.')) {
        diary++;
      } else if (k.startsWith('water.')) {
        water++;
      } else if (k.startsWith('fasting')) {
        fasting++;
      } else if (k.startsWith('body')) {
        body++;
      } else {
        other++;
      }
    }
    return <String, int>{
      'total': keys.length,
      'days': diary,
      'waterDays': water,
      'fasting': fasting,
      'body': body,
      'other': other,
    };
  }
}

/// 解析结果
class BackupParseResult {
  const BackupParseResult({
    this.data = const <String, dynamic>{},
    this.error = '',
    this.exportedAt = '',
  });

  final Map<String, dynamic> data;
  final String error;
  final String exportedAt;

  bool get ok => error.isEmpty;

  int get count => data.length;
}
