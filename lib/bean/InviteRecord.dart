import '../network/result.dart';

/// 邀请记录 —— `bean/InviteRecord.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class InviteRecord {
  const InviteRecord({
    this.id = 0,
    this.userName = '',
    this.userHead = '',
    this.integral = 0,
    this.status = 0,
    this.createTime = '',
  });

  final int id;
  final String userName;
  final String userHead;
  final int integral;
  final int status;
  final String createTime;

  static const InviteRecord empty = InviteRecord();

  factory InviteRecord.fromJson(Map<String, dynamic> j) => InviteRecord(
        id: j.intOf('id'),
        userName: j.strOf('userName'),
        userHead: j.strOf('userHead'),
        integral: j.intOf('integral'),
        status: j.intOf('status'),
        createTime: j.strOf('createTime'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'userName': userName,
        'userHead': userHead,
        'integral': integral,
        'status': status,
        'createTime': createTime,
      };
}
