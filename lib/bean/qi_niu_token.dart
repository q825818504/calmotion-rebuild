import '../network/result.dart';

/// 七牛上传凭证 —— `bean/qi_niu_token.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class QiniuToken {
  const QiniuToken({
    this.token = '',
    this.domain = '',
    this.bucket = '',
    this.expireTime = 0,
    this.uploadUrl = '',
  });

  final String token;
  final String domain;
  final String bucket;
  final int expireTime;
  final String uploadUrl;

  static const QiniuToken empty = QiniuToken();

  factory QiniuToken.fromJson(Map<String, dynamic> j) => QiniuToken(
        token: j.strOf('token'),
        domain: j.strOf('domain'),
        bucket: j.strOf('bucket'),
        expireTime: j.intOf('expireTime'),
        uploadUrl: j.strOf('uploadUrl'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'domain': domain,
        'bucket': bucket,
        'expireTime': expireTime,
        'uploadUrl': uploadUrl,
      };
}
