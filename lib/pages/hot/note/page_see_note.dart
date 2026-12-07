import 'dart:io';

import 'package:flutter/material.dart';

import '../../../bean/diary_note.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/text_style.dart';
import '../../../local/note_image_store.dart';
import '../../../widget/app_card.dart';
import 'page_write_note.dart';

/// 查看日记 —— 对应原工程 `pages/hot/note/page_see_note.dart`
class SeeNotePage extends StatefulWidget {
  const SeeNotePage({super.key, required this.note});

  final DiaryNote note;

  @override
  State<SeeNotePage> createState() => _SeeNotePageState();
}

class _SeeNotePageState extends State<SeeNotePage> {
  late DiaryNote _n = widget.note;

  Future<void> _edit() async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => WriteNotePage(note: _n)),
    );
    if (changed != true) return;
    // 从列表重新读一遍，拿到最新数据
    for (final DiaryNote n in DiaryNote.all()) {
      if (n.id == _n.id) {
        if (!mounted) return;
        setState(() => _n = n);
        break;
      }
    }
  }

  Future<void> _delete() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除日记'),
        content: const Text('确认删除这篇日记吗？配图也会一起删除，无法恢复。'),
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
    for (final String img in _n.images) {
      await NoteImageStore.remove(img);
    }
    await DiaryNote.remove(_n.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_n.date),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            tooltip: '编辑',
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: '删除',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_n.title.trim().isNotEmpty) ...<Widget>[
                  Text(_n.title.trim(),
                      style: AppTextStyle.titleMedium.copyWith(fontSize: 16)),
                  const SizedBox(height: 8),
                ],
                if (_n.content.trim().isNotEmpty)
                  Text(
                    _n.content.trim(),
                    style: AppTextStyle.bodyMedium.copyWith(
                      fontSize: 13,
                      height: 1.8,
                      color: AppColors.textPrimary,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(Icons.schedule,
                        size: 11, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(_stamp(_n.createdAt),
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
                    if (_n.updatedAt != _n.createdAt) ...<Widget>[
                      const SizedBox(width: 8),
                      Text('已编辑',
                          style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (_n.images.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            SectionTitle(title: '配图', action: '${_n.images.length} 张'),
            const SizedBox(height: 8),
            for (final String name in _n.images)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FutureBuilder<String>(
                  future: NoteImageStore.pathOf(name),
                  builder: (BuildContext c, AsyncSnapshot<String> snap) {
                    final String? p = snap.data;
                    if (p == null) return const SizedBox.shrink();
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(p),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 120,
                          alignment: Alignment.center,
                          color: AppColors.divider,
                          child: const Icon(Icons.broken_image_outlined,
                              color: AppColors.textHint),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _stamp(int ms) {
    if (ms <= 0) return '';
    final DateTime t = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-'
        '${t.day.toString().padLeft(2, '0')} '
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
}
