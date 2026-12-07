import 'dart:io';

import 'package:flutter/material.dart';

import '../../../bean/diary_note.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/text_style.dart';
import '../../../local/note_image_store.dart';
import '../../../widget/app_card.dart';
import 'page_see_note.dart';
import 'page_write_note.dart';

/// 日记列表（含搜索）—— 对应原工程 `pages/hot/note/page_note_list.dart`
class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  String _q = '';
  Map<String, List<DiaryNote>> _grouped = <String, List<DiaryNote>>{};
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _grouped = DiaryNote.grouped(query: _q);
    _total = _grouped.values.fold<int>(0, (int a, List<DiaryNote> b) => a + b.length);
    if (mounted) setState(() {});
  }

  Future<void> _openWrite([DiaryNote? n]) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => WriteNotePage(note: n)),
    );
    if (changed == true) _reload();
  }

  Future<void> _openSee(DiaryNote n) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => SeeNotePage(note: n)),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> dates = _grouped.keys.toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('饮食日记'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openWrite(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.search, size: 17, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      onChanged: (String v) {
                        _q = v;
                        _reload();
                      },
                      style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: '搜索标题、正文或日期',
                        hintStyle: AppTextStyle.caption.copyWith(
                            fontSize: 11.5, color: AppColors.textHint),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: dates.isEmpty
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                    children: <Widget>[
                      EmptyView(
                        asset: 'assets/images/3.0x/me_diary.png',
                        text: _q.isEmpty ? '还没有日记\n记录饮食、心情或体型变化' : '没有匹配的日记',
                        height: 220,
                      ),
                      if (_q.isEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        GreenButton(text: '写第一篇', onTap: () => _openWrite()),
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
                                  '日记只存在本机。配图会复制到应用目录，'
                                  '即使相册里的原图被删掉也不会裂图。',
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
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('共 $_total 篇',
                            style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
                      ),
                      for (final String d in dates) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 6),
                          child: Row(
                            children: <Widget>[
                              const Icon(Icons.calendar_today_outlined,
                                  size: 12, color: AppColors.textHint),
                              const SizedBox(width: 5),
                              Text(d,
                                  style: AppTextStyle.label.copyWith(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary)),
                              const SizedBox(width: 6),
                              Text('${_grouped[d]!.length} 篇',
                                  style: AppTextStyle.caption
                                      .copyWith(fontSize: 9.5)),
                            ],
                          ),
                        ),
                        for (final DiaryNote n in _grouped[d]!)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _card(n),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _card(DiaryNote n) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => _openSee(n),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (n.images.isNotEmpty)
            FutureBuilder<String>(
              future: NoteImageStore.pathOf(n.images.first),
              builder: (BuildContext c, AsyncSnapshot<String> snap) {
                final String? p = snap.data;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: p == null
                          ? Container(color: AppColors.divider)
                          : Image.file(File(p),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: AppColors.divider)),
                    ),
                  ),
                );
              },
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(n.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
                if (n.content.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    n.content.trim().replaceAll('\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption.copyWith(
                        fontSize: 10.5, height: 1.5),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    if (n.images.isNotEmpty) ...<Widget>[
                      const Icon(Icons.image_outlined,
                          size: 11, color: AppColors.textHint),
                      const SizedBox(width: 2),
                      Text('${n.images.length}',
                          style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
                      const SizedBox(width: 8),
                    ],
                    Text(_time(n.updatedAt),
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _time(int ms) {
    if (ms <= 0) return '';
    final DateTime t = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
}
