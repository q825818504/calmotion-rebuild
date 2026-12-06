import '../network/result.dart';

/// 积分流水 —— `bean/IntegralHistory.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class IntegralHistory {
  const IntegralHistory({
    this.id = 0,
    this.integral = 0,
    this.type = 0,
    this.title = '',
    this.desc = '',
    this.createTime = '',
    this.balance = 0,
  });

  final int id;
  final int integral;
  final int type;
  final String title;
  final String desc;
  final String createTime;
  final int balance;

  static const IntegralHistory empty = IntegralHistory();

  factory IntegralHistory.fromJson(Map<String, dynamic> j) => IntegralHistory(
        id: j.intOf('id'),
        integral: j.intOf('integral'),
        type: j.intOf('type'),
        title: j.strOf('title'),
        desc: j.strOf('desc'),
        createTime: j.strOf('createTime'),
        balance: j.intOf('balance'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'integral': integral,
        'type': type,
        'title': title,
        'desc': desc,
        'createTime': createTime,
        'balance': balance,
      };
}
