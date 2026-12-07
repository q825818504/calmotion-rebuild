import 'package:dio/dio.dart';

import '../local/json_safe.dart';
import '../local/local_store.dart';

/// 新版本信息
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.tagName,
    required this.notes,
    required this.pageUrl,
    this.apkUrl = '',
    this.publishedAt = '',
    this.sizeBytes = 0,
  });

  /// 去掉 v 前缀的版本号，如 `1.1.0`
  final String version;
  final String tagName;
  final String notes;

  /// Release 页面（浏览用）
  final String pageUrl;

  /// 直接下载地址（可选；没有附件时为空）
  final String apkUrl;
  final String publishedAt;
  final int sizeBytes;

  String get sizeText => sizeBytes <= 0
      ? ''
      : '${(sizeBytes / 1024 / 1024).toStringAsFixed(1)} MB';

  bool get hasApk => apkUrl.trim().isNotEmpty;

  bool get isNewerThan {
    // 占位：真正的比较在 UpdateChecker.compare 里
    return true;
  }
}

/// 检查结果
class UpdateResult {
  const UpdateResult({
    this.available = false,
    this.info,
    this.error = '',
    this.checkedAt = 0,
  });

  final bool available;
  final UpdateInfo? info;
  final String error;
  final int checkedAt;

  bool get failed => error.isNotEmpty;
}

/// 远程更新检查
///
/// 更新源默认是本仓库的 GitHub Releases（`q825818504/calmotion-rebuild`），
/// 可在「我的 → 关于 → 检查更新」里改成任意仓库，或在设置里改成自建端点。
///
/// 只做「发现新版本 + 给出下载入口」，**不自动下载安装**：
/// 自动安装需要 `REQUEST_INSTALL_PACKAGES` 权限，且签名必须与本机已装版本一致，
/// 否则会被系统拒绝或覆盖失败。让用户手动确认更稳妥。
class UpdateChecker {
  UpdateChecker._();

  static const String defaultRepo = 'q825818504/calmotion-rebuild';
  static const String _scope = 'update';
  static const String _repoKey = 'repo';
  static const String _lastKey = 'last';

  /// 用户配置的仓库（`owner/name`）
  static String repo() {
    final Map<String, dynamic> j = LocalStore.I.readMap(_scope, _repoKey);
    final String r = j.strOf('v');
    return r.trim().isEmpty ? defaultRepo : r.trim();
  }

  static Future<void> setRepo(String r) async {
    final String v = r.trim();
    if (v.isEmpty) {
      await LocalStore.I.remove(_scope, _repoKey);
    } else {
      await LocalStore.I.writeMap(_scope, <String, dynamic>{'v': v}, _repoKey);
    }
  }

  /// 上次检查结果（用于启动时展示角标）
  static UpdateResult? lastResult() {
    final Map<String, dynamic> j = LocalStore.I.readMap(_scope, _lastKey);
    if (j.isEmpty) return null;
    final int at = j.intOf('checkedAt');
    if (at <= 0) return null;
    if (!j.boolOf('available')) {
      return UpdateResult(checkedAt: at);
    }
    return UpdateResult(
      available: true,
      checkedAt: at,
      info: UpdateInfo(
        version: j.strOf('version'),
        tagName: j.strOf('tagName'),
        notes: j.strOf('notes'),
        pageUrl: j.strOf('pageUrl'),
        apkUrl: j.strOf('apkUrl'),
        publishedAt: j.strOf('publishedAt'),
        sizeBytes: j.intOf('sizeBytes'),
      ),
    );
  }

  static Future<void> _saveLast(UpdateResult r) async {
    final UpdateInfo? i = r.info;
    await LocalStore.I.writeMap(
      _scope,
      <String, dynamic>{
        'checkedAt': r.checkedAt,
        'available': r.available,
        'version': i?.version ?? '',
        'tagName': i?.tagName ?? '',
        'notes': i?.notes ?? '',
        'pageUrl': i?.pageUrl ?? '',
        'apkUrl': i?.apkUrl ?? '',
        'publishedAt': i?.publishedAt ?? '',
        'sizeBytes': i?.sizeBytes ?? 0,
      },
      _lastKey,
    );
  }

  /// 拉取最新 Release 并与 [currentVersion] 比较
  ///
  /// [currentVersion] 形如 `4.0.2` 或 `1.1.0`；tag 形如 `v1.1.0`。
  static Future<UpdateResult> check({
    required String currentVersion,
    String? repoOverride,
    Duration timeout = const Duration(seconds: 15),
    Duration minInterval = Duration.zero,
  }) async {
    // 频率限制：未认证的 GitHub API 只有 60 次/小时，
    // 静默检查用 minInterval 避免把额度刷光。
    if (minInterval > Duration.zero) {
      final UpdateResult? last = lastResult();
      if (last != null) {
        final int now = DateTime.now().millisecondsSinceEpoch;
        if (now - last.checkedAt < minInterval.inMilliseconds) {
          return UpdateResult(
            available: last.available,
            info: last.info,
            checkedAt: last.checkedAt,
          );
        }
      }
    }
    final String r = (repoOverride ?? repo()).trim();
    if (!r.contains('/')) {
      return const UpdateResult(error: '仓库格式应为 owner/repo');
    }
    final Dio dio = Dio(BaseOptions(
      connectTimeout: timeout,
      receiveTimeout: timeout,
      headers: <String, dynamic>{
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'calmotion-update-checker',
      },
      validateStatus: (int? c) => c != null && c < 500,
    ));

    try {
      final Response<dynamic> res = await dio
          .get<dynamic>('https://api.github.com/repos/$r/releases/latest');
      final int code = res.statusCode ?? 0;
      final dynamic data = res.data;

      if (code == 404) {
        // 没有 Release 时回退到 tags —— 仓库可能只打了 tag 没建 Release
        return await _fromTags(dio, r, currentVersion);
      }
      if (code >= 400) {
        final String msg = data is Map ? (data['message'] ?? '').toString() : '';
        if (msg.toLowerCase().contains('rate limit')) {
          return UpdateResult(
            error: 'GitHub API 限流（未登录每小时 60 次）。\n'
                '稍后再试，或到「更多 → 更新源」改成你自己的地址。',
            checkedAt: _now(),
          );
        }
        return UpdateResult(
          error: msg.isEmpty ? 'HTTP $code' : 'HTTP $code：$msg',
          checkedAt: _now(),
        );
      }
      if (data is! Map) {
        return UpdateResult(error: '响应格式不是 JSON 对象', checkedAt: _now());
      }

      final String tag = (data['tag_name'] ?? '').toString();
      final String version = _clean(tag);
      final String notes = (data['body'] ?? '').toString();
      final String pageUrl = (data['html_url'] ?? '').toString();
      final String published = (data['published_at'] ?? '').toString();

      // 优先找 .apk 附件
      String apkUrl = '';
      int apkSize = 0;
      final dynamic assets = data['assets'];
      if (assets is List) {
        for (final dynamic a in assets) {
          if (a is! Map) continue;
          final String name = (a['name'] ?? '').toString().toLowerCase();
          if (!name.endsWith('.apk')) continue;
          apkUrl = (a['browser_download_url'] ?? '').toString();
          apkSize = a['size'] is num ? (a['size'] as num).toInt() : 0;
          break;
        }
      }

      final UpdateInfo info = UpdateInfo(
        version: version,
        tagName: tag,
        notes: notes,
        pageUrl: pageUrl,
        apkUrl: apkUrl,
        publishedAt: published,
        sizeBytes: apkSize,
      );

      final bool newer = compareVersions(version, currentVersion) > 0;
      final UpdateResult result = UpdateResult(
        available: newer,
        info: info,
        checkedAt: _now(),
      );
      await _saveLast(result);
      return result;
    } on DioException catch (e) {
      return UpdateResult(
        error: _describe(e),
        checkedAt: _now(),
      );
    } catch (e) {
      return UpdateResult(error: '$e', checkedAt: _now());
    }
  }

  /// 没有 Release 时用 tags 兜底：只能拿到版本号，没有说明与 APK 直链
  static Future<UpdateResult> _fromTags(
    Dio dio,
    String repo,
    String currentVersion,
  ) async {
    try {
      final Response<dynamic> res = await dio
          .get<dynamic>('https://api.github.com/repos/$repo/tags');
      final int code = res.statusCode ?? 0;
      if (code >= 400) {
        return UpdateResult(
          error: '仓库 $repo 没有 Release 也没有 tag（HTTP $code）',
          checkedAt: _now(),
        );
      }
      final dynamic list = res.data;
      if (list is! List || list.isEmpty) {
        return UpdateResult(
          error: '仓库 $repo 还没有任何 tag 或 Release',
          checkedAt: _now(),
        );
      }
      final dynamic first = list.first;
      if (first is! Map) {
        return UpdateResult(error: 'tags 响应格式异常', checkedAt: _now());
      }
      final String tag = (first['name'] ?? '').toString();
      final String version = _clean(tag);
      if (version.isEmpty) {
        return UpdateResult(error: 'tag 名为空', checkedAt: _now());
      }
      final bool newer = compareVersions(version, currentVersion) > 0;
      final UpdateResult r = UpdateResult(
        available: newer,
        info: UpdateInfo(
          version: version,
          tagName: tag,
          notes: '',
          pageUrl: 'https://github.com/$repo/releases',
        ),
        checkedAt: _now(),
      );
      await _saveLast(r);
      return r;
    } on DioException catch (e) {
      return UpdateResult(error: _describe(e), checkedAt: _now());
    }
  }

  /// 去掉 `v` / `V` 前缀与多余空白
  static String _clean(String tag) {
    String t = tag.trim();
    if (t.startsWith('v') || t.startsWith('V')) t = t.substring(1);
    return t;
  }

  /// 语义化版本比较：a > b 返回正数，相等 0，小于负数
  ///
  /// 支持 `1.2`、`1.2.3`、`1.2.3+4`、`1.2.3-beta` 这类形式；
  /// 数字段按整数比，非数字段按字符串比（预发布版小于正式版）。
  static int compareVersions(String a, String b) {
    String norm(String s) => _clean(s).split('+').first.trim();
    final String sa = norm(a);
    final String sb = norm(b);
    if (sa == sb) return 0;

    final List<String> pa = sa.split(RegExp(r'[.-]'));
    final List<String> pb = sb.split(RegExp(r'[.-]'));
    final int n = pa.length > pb.length ? pa.length : pb.length;

    for (int i = 0; i < n; i++) {
      final String x = i < pa.length ? pa[i] : '0';
      final String y = i < pb.length ? pb[i] : '0';
      final int? xi = int.tryParse(x);
      final int? yi = int.tryParse(y);
      if (xi != null && yi != null) {
        if (xi != yi) return xi - yi;
      } else {
        // 有预发布后缀的一方更小
        if (xi == null && yi != null) return -1;
        if (xi != null && yi == null) return 1;
        final int c = x.compareTo(y);
        if (c != 0) return c;
      }
    }
    return 0;
  }

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  static String _describe(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时：检查网络或代理';
      case DioExceptionType.receiveTimeout:
        return '响应超时：稍后再试';
      case DioExceptionType.connectionError:
        return '无法连接 api.github.com（国内网络常需要代理）';
      default:
        return '请求失败：${e.message ?? e.error ?? "未知"}';
    }
  }
}
