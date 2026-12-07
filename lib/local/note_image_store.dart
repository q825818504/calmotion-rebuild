import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 日记图片存储：把用户选的图片复制到 `<appDocDir>/notes/`，
/// 只把**文件名**存进 `DiaryNote.images`。
///
/// 这样做的好处：相册原图被删/移动后，日记里的图仍然在。
class NoteImageStore {
  NoteImageStore._();

  static Directory? _dir;

  static Future<Directory> dir() async {
    if (_dir != null) return _dir!;
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory d = Directory(p.join(base.path, 'notes'));
    if (!await d.exists()) await d.create(recursive: true);
    _dir = d;
    return d;
  }

  /// 把一张图复制进来，返回文件名
  static Future<String> add(String sourcePath) async {
    final Directory d = await dir();
    final String ext = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final String name =
        'n${DateTime.now().microsecondsSinceEpoch}$ext';
    final File dst = File(p.join(d.path, name));
    await File(sourcePath).copy(dst.path);
    return name;
  }

  /// 文件名 -> 绝对路径（可能不存在）
  static Future<String> pathOf(String name) async {
    final Directory d = await dir();
    return p.join(d.path, name);
  }

  static Future<void> remove(String name) async {
    try {
      final String f = await pathOf(name);
      final File file = File(f);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
