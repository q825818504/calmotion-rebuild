import '../network/result.dart';

/// AI 额度 —— `bean/AINum.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class AiNum {
  const AiNum({
    this.leftTimes = 0,
    this.totalTimes = 0,
    this.battery = 0,
    this.maxBattery = 0,
    this.vipBattery = 0,
    this.resetTime = '',
  });

  final int leftTimes;
  final int totalTimes;
  final int battery;
  final int maxBattery;
  final int vipBattery;
  final String resetTime;

  static const AiNum empty = AiNum();

  factory AiNum.fromJson(Map<String, dynamic> j) => AiNum(
        leftTimes: j.intOf('leftTimes'),
        totalTimes: j.intOf('totalTimes'),
        battery: j.intOf('battery'),
        maxBattery: j.intOf('maxBattery'),
        vipBattery: j.intOf('vipBattery'),
        resetTime: j.strOf('resetTime'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'leftTimes': leftTimes,
        'totalTimes': totalTimes,
        'battery': battery,
        'maxBattery': maxBattery,
        'vipBattery': vipBattery,
        'resetTime': resetTime,
      };
}
