import '../local/json_safe.dart';

/// 配置版本 —— `bean/ConfigVersion.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class ConfigVersion {
  const ConfigVersion({
    this.version = 0,
    this.forceUpdate = false,
    this.updateUrl = '',
    this.updateNote = '',
    this.minVersion = '',
  });

  final int version;
  final bool forceUpdate;
  final String updateUrl;
  final String updateNote;
  final String minVersion;

  static const ConfigVersion empty = ConfigVersion();

  factory ConfigVersion.fromJson(Map<String, dynamic> j) => ConfigVersion(
        version: j.intOf('version'),
        forceUpdate: j.boolOf('forceUpdate'),
        updateUrl: j.strOf('updateUrl'),
        updateNote: j.strOf('updateNote'),
        minVersion: j.strOf('minVersion'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': version,
        'forceUpdate': forceUpdate,
        'updateUrl': updateUrl,
        'updateNote': updateNote,
        'minVersion': minVersion,
      };
}
