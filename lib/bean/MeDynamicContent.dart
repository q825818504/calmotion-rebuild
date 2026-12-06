import '../local/json_safe.dart';

/// 动态内容 —— `bean/MeDynamicContent.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class DiaryNote {
  const DiaryNote({
    this.id = 0,
    this.content = '',
    this.picList = '',
    this.createTime = '',
    this.likeCount = 0,
    this.commentCount = 0,
    this.userName = '',
    this.userHead = '',
  });

  final int id;
  final String content;
  final String picList;
  final String createTime;
  final int likeCount;
  final int commentCount;
  final String userName;
  final String userHead;

  static const DiaryNote empty = DiaryNote();

  factory DiaryNote.fromJson(Map<String, dynamic> j) => DiaryNote(
        id: j.intOf('id'),
        content: j.strOf('content'),
        picList: j.strOf('picList'),
        createTime: j.strOf('createTime'),
        likeCount: j.intOf('likeCount'),
        commentCount: j.intOf('commentCount'),
        userName: j.strOf('userName'),
        userHead: j.strOf('userHead'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'content': content,
        'picList': picList,
        'createTime': createTime,
        'likeCount': likeCount,
        'commentCount': commentCount,
        'userName': userName,
        'userHead': userHead,
      };
}
