import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/backup_service.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';

/// 数据备份 / 恢复 —— 本地版专属页面。
///
/// 本地版没有云端同步，换机或重装会丢数据，因此这里提供两条互不依赖的通道：
/// **文件**（应用文档目录）与**剪贴板**（整段 JSON）。
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  Map<String, int> _summary = const <String, int>{};
  String _exportedPath = '';
  List<File> _files = const <File>[];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final Map<String, int> s = BackupService.summary();
    final List<File> files = await BackupService.listBackups();
    if (!mounted) return;
    setState(() {
      _summary = s;
      _files = files;
    });
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _exportFile() async {
    setState(() => _busy = true);
    try {
      final String path = await BackupService.exportToFile();
      if (!mounted) return;
      setState(() => _exportedPath = path);
      _toast('已导出到文件');
      await _refresh();
    } catch (e) {
      if (mounted) _toast('导出失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyJson() async {
    await BackupService.exportToClipboard();
    if (!mounted) return;
    final int n = BackupService.summary()['total'] ?? 0;
    _toast('已复制 $n 条数据到剪贴板');
  }

  Future<void> _importClipboard({bool merge = false}) async {
    final bool? ok = await _confirm(
        merge ? '从剪贴板合并' : '从剪贴板恢复',
        merge
            ? '备份里的记录会与本机数据合并（同一天取并集），'
                '本机档案不会被覆盖。'
            : '这会覆盖本机当前的全部数据。恢复前建议先导出一份备份。');
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final int n = await BackupService.restoreFromClipboard(merge: merge);
      if (!mounted) return;
      await context.read<ProfileModel>().load();
      if (!mounted) return;
      _toast('恢复完成，共 $n 条');
      await _refresh();
    } catch (e) {
      if (mounted) _toast('恢复失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importFile(File f, {bool merge = false}) async {
    final bool? ok = await _confirm(
        merge ? '合并这个备份' : '恢复备份',
        '文件：${f.uri.pathSegments.last}\n'
        '${merge ? '与现有数据合并（同一天取并集，档案不覆盖）。' : '这会覆盖本机当前的全部数据。'}');
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final int n = await BackupService.restoreFromFile(f, merge: merge);
      if (!mounted) return;
      await context.read<ProfileModel>().load();
      if (!mounted) return;
      _toast('恢复完成，共 $n 条');
      await _refresh();
    } catch (e) {
      if (mounted) _toast('恢复失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirm(String title, String content) => showDialog<bool>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          title: Text(title),
          content: Text(content, style: AppTextStyle.bodySmall),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(true),
              child: const Text('继续'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('数据备份'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: <Widget>[
          // 概览
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '本机数据',
                  icon: Icons.storage_outlined,
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    _stat('记录天数', _summary['days'] ?? 0),
                    _stat('饮水天数', _summary['waterDays'] ?? 0),
                    _stat('断食条目', _summary['fasting'] ?? 0),
                    _stat('身体记录', _summary['body'] ?? 0),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '共 ${_summary['total'] ?? 0} 个数据键，全部存放在本机，不上传。',
                  style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 导出
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '导出',
                  icon: Icons.upload_outlined,
                ),
                const SizedBox(height: 10),
                GreenButton(
                  text: '导出到文件',
                  loading: _busy,
                  onTap: _busy ? null : _exportFile,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _copyJson,
                  icon: const Icon(Icons.copy_all_outlined, size: 16),
                  label: const Text('复制 JSON 到剪贴板'),
                ),
                if (_exportedPath.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryWash,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('已导出：', style: AppTextStyle.caption),
                        const SizedBox(height: 3),
                        SelectableText(
                          _exportedPath,
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 10,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 导入
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '恢复',
                  icon: Icons.download_outlined,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _importClipboard(),
                  icon: const Icon(Icons.content_paste_outlined, size: 16),
                  label: const Text('从剪贴板覆盖恢复'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _importClipboard(merge: true),
                  icon: const Icon(Icons.merge_type, size: 16),
                  label: const Text('从剪贴板合并（保留本机）'),
                ),
                if (_files.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text('本机备份文件', style: AppTextStyle.label),
                  const SizedBox(height: 6),
                  for (final File f in _files)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _busy ? null : () => _importFile(f),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.description_outlined,
                                size: 15, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                f.uri.pathSegments.last,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.caption,
                              ),
                            ),
                            const Icon(Icons.restore,
                                size: 15, color: AppColors.textHint),
                          ],
                        ),
                      ),
                    ),
                ] else ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    '还没有本机备份文件，先点上面的「导出到文件」。',
                    style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          const AppCard(
            color: AppColors.primaryWash,
            child: Text(
              '说明：\n'
              '· 备份内容是明文 JSON，包含你的记录与身高体重等资料。\n'
              '· 恢复会覆盖当前全部数据，操作前建议先导出一份。\n'
              '· 卸载应用会连同备份文件一起清除，重要数据请另存到手机其它目录。',
              style: TextStyle(
                fontFamily: AppTextStyle.fontPrimary,
                fontSize: 11,
                height: 1.7,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, int value) => Expanded(
        child: Column(
          children: <Widget>[
            Text(
              '$value',
              style: AppTextStyle.numberSmall.copyWith(
                fontSize: 18,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
          ],
        ),
      );
}
