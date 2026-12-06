import 'package:flutter/foundation.dart';

/// 本地配置 —— 替代原工程 `ConfigModel`（原实现拉取 `getConfig` /
/// `getConfigVipNew` 并含会员套餐）。
///
/// 本地无限制版只保留"纯功能开关"，全部默认为开启，且不联网。
class ConfigModel extends ChangeNotifier {
  /// 是否展示「引导」入口
  bool showGuide = true;

  /// 是否启用语音输入（本地端不做识别，仅控制入口显隐）
  bool voiceEnable = true;

  /// 是否启用 AI 拍照入口（本地无模型，仅控制入口显隐）
  bool aiPhotoEnable = true;

  /// 是否启用深色模式切换入口
  bool themeSwitchEnable = true;

  /// 每页列表分页大小
  int pageSize = 20;

  /// 免责声明是否已读
  bool disclaimerAccepted = false;

  void setDisclaimerAccepted(bool v) {
    if (disclaimerAccepted == v) return;
    disclaimerAccepted = v;
    notifyListeners();
  }

  void setShowGuide(bool v) {
    showGuide = v;
    notifyListeners();
  }

  @override
  String toString() => 'ConfigModel(guide: $showGuide, voice: $voiceEnable)';
}
