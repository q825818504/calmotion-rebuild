import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bean/User.dart';
import '../constant/api_path.dart';
import '../constant/constant.dart';
import '../network/http_manager.dart';
import '../network/result.dart';

/// 用户状态 — 对应原工程 `package:fitness/bean/User.dart` + `utils/Setting.dart` 组合。
class UserModel extends ChangeNotifier {
  UserModel(this._prefs);

  final SharedPreferences _prefs;

  User _user = User.empty;
  User get user => _user;

  String get token => _user.token;
  bool get isLogin => _user.isLogin;
  bool get isVip => _user.isVip;

  /// token 失效回调（由 `ResponseInterceptor` 调用）
  void onTokenExpired() {
    if (!isLogin) return;
    clear();
  }

  Future<void> restore() async {
    final String? raw = _prefs.getString(Constant.kUserInfo);
    final String? token = _prefs.getString(Constant.kToken);
    if (raw != null && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> j =
            jsonDecode(raw) as Map<String, dynamic>;
        _user = User.fromJson(j).copyWith(token: token ?? '');
      } catch (_) {
        _user = User.empty;
      }
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs.setString(Constant.kUserInfo, jsonEncode(_user.toJson()));
    await _prefs.setString(Constant.kToken, _user.token);
    HttpManager.I.setToken(_user.token);
  }

  Future<void> save(User value) async {
    _user = value;
    await _persist();
    notifyListeners();
  }

  Future<void> patch(User Function(User) transform) async {
    _user = transform(_user);
    await _persist();
    notifyListeners();
  }

  Future<void> clear() async {
    _user = User.empty;
    await _prefs.remove(Constant.kUserInfo);
    await _prefs.remove(Constant.kToken);
    HttpManager.I.setToken(null);
    notifyListeners();
  }

  // ── 接口 ────────────────────────────────────────────────────

  /// 手机号 + 验证码登录
  Future<ApiResult<Map<String, dynamic>>> loginByPhoneWithCode({
    required String phone,
    required String code,
    String region = 'CN',
  }) async {
    final ApiResult<Map<String, dynamic>> r = await HttpManager.I.post(
      FitnessApi.LoginByPhoneWithCode,
      body: <String, dynamic>{
        'phone': phone,
        'smsCode': code,
        'region': region,
      },
      withToken: false,
    );
    if (r.isOk) await save(User.fromJson(r.data ?? <String, dynamic>{}));
    return r;
  }

  Future<ApiResult<Map<String, dynamic>>> getSmsCodeByLogin(String phone) =>
      HttpManager.I.post(
        FitnessApi.GetSmsCodeByLogin,
        body: <String, dynamic>{'phone': phone},
        withToken: false,
      );

  /// 拉取最新用户资料
  Future<void> refreshProfile() async {
    if (!isLogin) return;
    final ApiResult<Map<String, dynamic>> r =
        await HttpManager.I.post(FitnessApi.GetDetailUser);
    if (r.isOk) {
      await save(User.fromJson(r.data ?? <String, dynamic>{}).copyWith(
        token: _user.token,
      ));
    }
  }

  Future<void> logout() async {
    await HttpManager.I.post(FitnessApi.LoginOut);
    await clear();
  }

  @override
  String toString() => 'UserModel(login: $isLogin, vip: ${_user.vipType})';
}
