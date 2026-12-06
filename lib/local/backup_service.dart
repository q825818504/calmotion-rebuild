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

  /// 从文本恢复（覆盖）
  static Future<int> restoreFromText(String text) async {
    final BackupParseResult r = parse(text);
    if (!r.ok) throw FormatException(r.error);
    return _s.restoreAll(r.data);
  }

  /// 从剪贴板恢复
  static Future<int> restoreFromClipboard() async {
    final ClipboardData? d = await Clipboard.getData(Clipboard.kTextPlain);
    final String? text = d?.text;
    if (text == null || text.isEmpty) {
      throw const FormatException('剪贴板里没有文本');
    }
    return restoreFromText(text);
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

  static Future<int> restoreFromFile(File f) async {
    final String text = await f.readAsString();
    return restoreFromText(text);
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
