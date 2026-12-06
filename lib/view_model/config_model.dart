import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bean/vip_item.dart';
import '../constant/api_path.dart';
import '../constant/constant.dart';
import '../network/http_manager.dart';
import '../network/result.dart';

/// 服务端下发配置 — 对应原工程 `package:fitness/bean/config.dart`
/// + `view_model/config_model.dart`。
///
/// 接口：`getConfig` / `getConfigVersion` / `getConfigVipNew`。
class ConfigModel extends ChangeNotifier {
  ConfigModel(this._prefs);

  final SharedPreferences _prefs;

  int _version = 0;
  int get version => _version;

  /// 是否展示广告（非会员）
  bool showAd = true;

  /// AI 每日免费次数
  int aiFreeTimes = 3;

  /// 是否开启语音输入
  bool voiceEnable = true;

  /// 是否开启 AI 拍照识别
  bool aiPhotoEnable = true;

  /// 客服企微二维码
  String serviceQr = '';

  /// 更新提示
  String updateUrl = '';
  String updateNote = '';
  bool forceUpdate = false;

  /// 会员权益列表（原工程 `vip_item.dart`）
  final List<VipItem> vipItems = <VipItem>[];

  Map<String, dynamic> _raw = <String, dynamic>{};
  Map<String, dynamic> get raw => _raw;

  Future<void> load() async {
    _version = _prefs.getInt(Constant.kConfigVersion) ?? 0;
    final String? cache = _prefs.getString('config');
    if (cache != null && cache.isNotEmpty) {
      try {
        _apply(jsonDecode(cache) as Map<String, dynamic>);
      } catch (_) {}
    }
    notifyListeners();
    // 后台静默刷新
    refresh(silent: true);
  }

  Future<void> refresh({bool silent = false}) async {
    final ApiResult<Map<String, dynamic>> ver =
        await HttpManager.I.get(FitnessApi.GetConfigVersion, withToken: false);
    final int remote = ver.isOk ? (ver.data?.intOf('version') ?? 0) : 0;
    if (remote != 0 && remote == _version) return;

    final ApiResult<Map<String, dynamic>> r =
        await HttpManager.I.get(FitnessApi.GetConfig, withToken: false);
    if (!r.isOk) return;

    _version = remote != 0 ? remote : _version + 1;
    _apply(r.data ?? <String, dynamic>{});
    await _prefs.setInt(Constant.kConfigVersion, _version);
    await _prefs.setString('config', jsonEncode(_raw));
    if (!silent) notifyListeners();
  }

  void _apply(Map<String, dynamic> j) {
    _raw = j;
    showAd = j.boolOf('showAd', true);
    aiFreeTimes = j.intOf('aiFreeTimes', 3);
    voiceEnable = j.boolOf('voiceEnable', true);
    aiPhotoEnable = j.boolOf('aiPhotoEnable', true);
    serviceQr = j.strOf('serviceQr');
    updateUrl = j.strOf('updateUrl');
    updateNote = j.strOf('updateNote');
    forceUpdate = j.boolOf('forceUpdate');

    vipItems
      ..clear()
      ..addAll(j.listOf<VipItem>(
        'vipList',
        VipItem.fromJson,
      ));
  }

  @override
  String toString() => 'ConfigModel(v$_version)';
}
