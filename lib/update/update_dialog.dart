import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';
import '../widget/app_card.dart';
import 'update_checker.dart';

/// 检查更新 —— 对应原工程 `pages/me/update_dailog.dart`
///
/// 更新源是本仓库的 GitHub Releases。只发现新版本并给出入口，
/// 不自动下载安装（见 `UpdateChecker` 顶部说明）。
class UpdateDialog {
  UpdateDialog._();

  /// 手动检查：显示结果对话框
  static Future<void> show(BuildContext context) async {
    final PackageInfo pkg = await PackageInfo.fromPlatform();
    final String current = pkg.version;

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext c) => _CheckingDialog(current: current),
    );

    final UpdateResult r = await UpdateChecker.check(currentVersion: current);

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // 关掉 loading
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (BuildContext c) => _ResultDialog(result: r, current: current),
    );
  }

  /// 启动时静默检查（不打扰用户，只在有新版本时提示一次）
  static Future<UpdateResult?> checkSilently() async {
    try {
      final PackageInfo pkg = await PackageInfo.fromPlatform();
      final UpdateResult r = await UpdateChecker.check(
        currentVersion: pkg.version,
        // 静默检查 6 小时内最多一次，避免刷爆 GitHub 的匿名额度
        minInterval: const Duration(hours: 6),
      );
      return r.available ? r : null;
    } catch (_) {
      return null;
    }
  }

  /// 打开链接
  static Future<void> openUrl(BuildContext context, String url) async {
    if (url.trim().isEmpty) return;
    try {
      final Uri u = Uri.parse(url);
      final bool ok = await launchUrl(u, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('无法打开：$url')));
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('打开失败：$e')));
    }
  }
}

class _CheckingDialog extends StatelessWidget {
  const _CheckingDialog({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      content: Row(
        children: <Widget>[
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text('正在检查（当前 $current）', style: AppTextStyle.bodyMedium),
        ],
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.result, required this.current});

  final UpdateResult result;
  final String current;

  @override
  Widget build(BuildContext context) {
    final UpdateInfo? info = result.info;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Row(
        children: <Widget>[
          Icon(
            result.failed
                ? Icons.error_outline
                : (result.available
                    ? Icons.system_update_alt
                    : Icons.check_circle_outline),
            size: 20,
            color: result.failed
                ? AppColors.error
                : (result.available ? AppColors.primary : AppColors.textHint),
          ),
          const SizedBox(width: 8),
          Text(
            result.failed
                ? '检查失败'
                : (result.available ? '发现新版本' : '已是最新'),
            style: AppTextStyle.titleMedium.copyWith(fontSize: 16),
          ),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (result.failed) ...<Widget>[
                Text(result.error,
                    style: AppTextStyle.caption
                        .copyWith(fontSize: 11, height: 1.6)),
                const SizedBox(height: 8),
                Text(
                  '更新源：${UpdateChecker.repo()}\n'
                  '国内直连 api.github.com 常常失败，可挂代理，'
                  '或到「我的 → 关于 → 更多 → 更新源」改成自建地址。',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 10,
                    height: 1.6,
                    color: AppColors.textHint,
                  ),
                ),
              ] else if (result.available && info != null) ...<Widget>[
                Row(
                  children: <Widget>[
                    PillTag(text: '当前 $current', color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, size: 12, color: AppColors.textHint),
                    const SizedBox(width: 6),
                    PillTag(text: info.tagName, color: AppColors.primary),
                  ],
                ),
                if (info.sizeText.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Text('安装包 ${info.sizeText}',
                      style:
                          AppTextStyle.caption.copyWith(fontSize: 10)),
                ],
                if (info.publishedAt.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text('发布于 ${info.publishedAt.substring(0, 10)}',
                      style: AppTextStyle.caption.copyWith(fontSize: 10)),
                ],
                if (info.notes.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text('更新说明', style: AppTextStyle.label),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      info.notes.trim().length > 800
                          ? '${info.notes.trim().substring(0, 800)}…'
                          : info.notes.trim(),
                      style: AppTextStyle.caption
                          .copyWith(fontSize: 10, height: 1.6),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  '更新不会自动安装：请在浏览器里下载后手动安装。'
                  '若提示「签名不一致」，需先卸载当前版本（会清空本机数据，'
                  '建议先导出备份）。',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 10,
                    height: 1.6,
                    color: AppColors.textHint,
                  ),
                ),
              ] else
                Text(
                  '当前版本 $current 已是最新。',
                  style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
        if (result.available && info != null)
          if (info.hasApk)
            TextButton(
              onPressed: () {
                UpdateDialog.openUrl(context, info.apkUrl);
              },
              child: const Text('下载安装包'),
            ),
        if (result.available && info != null)
          TextButton(
            onPressed: () {
              UpdateDialog.openUrl(context, info.pageUrl);
            },
            child: const Text('打开发布页'),
          ),
      ],
    );
  }
}

/// 更新源设置（About → 更多）
class UpdateSourceSheet extends StatefulWidget {
  const UpdateSourceSheet({super.key});

  @override
  State<UpdateSourceSheet> createState() => _UpdateSourceSheetState();
}

class _UpdateSourceSheetState extends State<UpdateSourceSheet> {
  late final TextEditingController _c =
      TextEditingController(text: UpdateChecker.repo());

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dividerDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('更新源', style: AppTextStyle.titleMedium),
          const SizedBox(height: 4),
          Text(
            '填 GitHub 仓库 owner/repo，默认 ${UpdateChecker.defaultRepo}。'
            '检查走 GitHub Releases API，只读公开信息。',
            style: AppTextStyle.caption.copyWith(fontSize: 10, height: 1.6),
          ),
          const SizedBox(height: 10),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F5),
              borderRadius: BorderRadius.circular(9),
            ),
            child: TextField(
              controller: _c,
              style: AppTextStyle.bodyMedium.copyWith(fontSize: 12),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'owner/repo',
              ),
            ),
          ),
          const SizedBox(height: 14),
          GreenButton(
            text: '保存',
            onTap: () async {
              await UpdateChecker.setRepo(_c.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
