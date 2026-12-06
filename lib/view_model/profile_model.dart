import 'package:flutter/foundation.dart';

import '../bean/Profile.dart';
import '../local/local_repository.dart';

/// 本地档案状态 —— 替代原工程的 `UserModel`。
///
/// 与原实现的区别：
/// - 没有 token / 登录 / 登出 / 失效重登
/// - 没有 VIP 等级与 AI 电量
/// - 只有一份设备本地档案，`save()` 直接落盘
class ProfileModel extends ChangeNotifier {
  ProfileModel();

  final LocalRepository _repo = LocalRepository.I;

  Profile _profile = Profile.empty;
  Profile get profile => _profile;

  bool _ready = false;
  bool get ready => _ready;

  // ── 派生 ────────────────────────────────────────────────────

  bool get hasProfile => _ready && _profile.createdAt > 0;

  double get bmi => _profile.bmi;
  String get bmiLevel => _profile.bmiLevel;
  double get idealWeight => _profile.idealWeight;

  /// 与目标体重的差值（负数=需要减重）
  double get weightGap => _profile.targetWeight - _profile.weight;

  /// 每日推荐热量（本地算法）
  double get recommendCalorie => Profile.recommendCalorie(
        weightKg: _profile.weight,
        heightCm: _profile.height,
        age: _ageOf(_profile.birth),
        sex: _profile.sex,
        targetWeight: _profile.targetWeight,
      );

  int _ageOf(String birth) {
    if (birth.isEmpty) return 28;
    final DateTime? d = DateTime.tryParse(birth);
    if (d == null) return 28;
    final DateTime now = DateTime.now();
    int age = now.year - d.year;
    if (now.month < d.month || (now.month == d.month && now.day < d.day)) {
      age--;
    }
    return age.clamp(10, 100);
  }

  // ── 读写 ────────────────────────────────────────────────────

  Future<void> load() async {
    _profile = _repo.loadProfile();
    _ready = true;
    notifyListeners();
  }

  Future<void> save(Profile next) async {
    _profile = next;
    _ready = true;
    await _repo.saveProfile(next);
    notifyListeners();
  }

  Future<void> patch(Profile Function(Profile) transform) =>
      save(transform(_profile));

  /// 首次启动写入初始化时间戳
  Future<void> ensureInitialized() async {
    await load();
    if (_profile.createdAt == 0) {
      await save(_profile.copyWith(
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ));
    }
  }

  /// 重置档案（设置页「清除数据」）
  Future<void> reset() async {
    await _repo.wipeAll();
    _profile = Profile.empty;
    _ready = false;
    await ensureInitialized();
    notifyListeners();
  }

  @override
  String toString() => 'ProfileModel(${_profile.name}, '
      '${_profile.height}cm/${_profile.weight}kg)';
}
