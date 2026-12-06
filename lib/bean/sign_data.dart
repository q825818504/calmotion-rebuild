import '../local/json_safe.dart';

/// 签到 —— `bean/sign_data.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class SignData {
  const SignData({
    this.signDays = 0,
    this.todaySigned = false,
    this.integral = 0,
    this.weekSignList = '',
    this.continuousDays = 0,
  });

  final int signDays;
  final bool todaySigned;
  final int integral;
  final String weekSignList;
  final int continuousDays;

  static const SignData empty = SignData();

  factory SignData.fromJson(Map<String, dynamic> j) => SignData(
        signDays: j.intOf('signDays'),
        todaySigned: j.boolOf('todaySigned'),
        integral: j.intOf('integral'),
        weekSignList: j.strOf('weekSignList'),
        continuousDays: j.intOf('continuousDays'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'signDays': signDays,
        'todaySigned': todaySigned,
        'integral': integral,
        'weekSignList': weekSignList,
        'continuousDays': continuousDays,
      };
}
