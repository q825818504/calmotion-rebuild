import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../bean/body_data.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 身体数据列表（含体型照片）—— 对应原工程
/// `pages/body/page_body_list.dart` + `body_pic_add.dart`
class BodyListPage extends StatefulWidget {
  const BodyListPage({super.key});

  @override
  State<BodyListPage> createState() => _BodyListPageState();
}

class _BodyListPageState extends State<BodyListPage> {
  List<BodyData> _list = const <BodyData>[];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _list = LocalRepository.I.bodyRecords();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _delete(BodyData d) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确认删除 ${d.recordDate} 的体重记录'
            '（${d.weight.toStringAsFixed(1)} kg）吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalRepository.I.removeBodyRecord(d.recordDate);
    _reload();
  }

  // ── 照片 ──

  Future<Directory> _photoDir() async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory d = Directory(p.join(base.path, 'body'));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  String _photoName(String date) => 'body_$date.jpg';

  Future<String> _photoPath(String date) async {
    final Directory d = await _photoDir();
    return p.join(d.path, _photoName(date));
  }

  Future<void> _addPhoto(BodyData d) async {
    try {
      final XFile? f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (f == null) return;
      final String dst = await _photoPath(d.recordDate);
      await File(f.path).copy(dst);
      if (!mounted) return;
      setState(() {});
      _toast('已添加 ${d.recordDate} 的体型照片');
    } catch (e) {
      _toast('选图失败：$e', error: true);
    }
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        backgroundColor: error ? AppColors.error : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('身体数据'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: _list.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: <Widget>[
                const EmptyView(
                  asset: 'assets/images/3.0x/body_empty.png',
                  text: '还没有体重记录\n去身体数据页记录第一条',
                  height: 220,
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(Icons.info_outline,
                          size: 15, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '每次记录会带上体重、BMI、体脂率；'
                          '同一天只保留一条（再次记录会覆盖）。\n'
                          '点条目右侧的相机可以为那天添加一张体型照片。',
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 10.5,
                            height: 1.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              itemCount: _list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext c, int i) {
                final BodyData d = _list[i];
                final BodyData? prev =
                    i + 1 < _list.length ? _list[i + 1] : null;
                final double? delta =
                    prev == null ? null : d.weight - prev.weight;
                return AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      FutureBuilder<String>(
                        future: _photoPath(d.recordDate),
                        builder:
                            (BuildContext c, AsyncSnapshot<String> snap) {
                          final String? path = snap.data;
                          final bool exists =
                              path != null && File(path).existsSync();
                          return GestureDetector(
                            onTap: () => _addPhoto(d),
                            onLongPress: () => _delete(d),
                            child: Container(
                              width: 54,
                              height: 54,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryWash,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: exists
                                  ? Image.file(File(path),
                                      fit: BoxFit.cover)
                                  : const Icon(Icons.add_a_photo_outlined,
                                      size: 18, color: AppColors.primary),
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(d.recordDate,
                                    style: AppTextStyle.bodyMedium
                                        .copyWith(fontSize: 12.5)),
                                const SizedBox(width: 6),
                                if (delta != null)
                                  PillTag(
                                    text:
                                        '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}kg',
                                    color: delta > 0
                                        ? AppColors.fat
                                        : AppColors.primary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                Text(
                                  '${d.weight.toStringAsFixed(1)} kg',
                                  style: AppTextStyle.titleSmall.copyWith(
                                    fontSize: 15,
                                    color: AppColors.primaryDeep,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'BMI ${d.bmi.toStringAsFixed(1)}'
                                  '${d.fatRate > 0 ? " · 体脂 ${d.fatRate.toStringAsFixed(1)}%" : ""}',
                                  style: AppTextStyle.caption
                                      .copyWith(fontSize: 9.5),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 16,
                        onPressed: () => _delete(d),
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.textHint),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
