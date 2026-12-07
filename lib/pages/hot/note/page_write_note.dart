import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../bean/diary_note.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/text_style.dart';
import '../../../local/note_image_store.dart';
import '../../../widget/app_card.dart';

/// 写日记 / 编辑日记 —— 对应原工程 `pages/hot/note/page_write_note.dart`
class WriteNotePage extends StatefulWidget {
  const WriteNotePage({super.key, this.note});

  final DiaryNote? note;

  @override
  State<WriteNotePage> createState() => _WriteNotePageState();
}

class _WriteNotePageState extends State<WriteNotePage> {
  late final TextEditingController _title;
  late final TextEditingController _content;
  late String _date;
  late List<String> _images;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final DiaryNote? n = widget.note;
    _title = TextEditingController(text: n?.title ?? '');
    _content = TextEditingController(text: n?.content ?? '');
    final DateTime now = DateTime.now();
    _date = n?.date.isNotEmpty == true
        ? n!.date
        : '${now.year}-${now.month.toString().padLeft(2, '0')}-'
            '${now.day.toString().padLeft(2, '0')}';
    _images = <String>[...?n?.images];
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final List<String> p = _date.split('-');
    final DateTime init = p.length == 3
        ? DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]))
        : DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: '选择日期',
    );
    if (picked == null) return;
    setState(() {
      _date = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-'
          '${picked.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _addImage() async {
    try {
      final XFile? f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (f == null) return;
      final String name = await NoteImageStore.add(f.path);
      if (!mounted) return;
      setState(() => _images = <String>[..._images, name]);
    } catch (e) {
      _toast('选图失败：$e', error: true);
    }
  }

  Future<void> _removeImage(String name) async {
    await NoteImageStore.remove(name);
    if (!mounted) return;
    setState(() => _images = _images.where((String e) => e != name).toList());
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty && _content.text.trim().isEmpty && _images.isEmpty) {
      _toast('写点什么再保存', error: true);
      return;
    }
    setState(() => _saving = true);
    final DiaryNote? old = widget.note;
    await DiaryNote.save(DiaryNote(
      id: old?.id ?? 0,
      date: _date,
      title: _title.text.trim(),
      content: _content.text.trim(),
      images: _images,
      createdAt: old?.createdAt ?? 0,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    _toast('已保存');
    Navigator.of(context).pop(true);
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
        title: Text(widget.note == null ? '写日记' : '编辑日记'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '保存中…' : '保存'),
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
                Row(
                  children: <Widget>[
                    const Icon(Icons.event_outlined,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _pickDate,
                      behavior: HitTestBehavior.opaque,
                      child: Text(
                        '$_date  ▾',
                        style: AppTextStyle.bodyMedium.copyWith(
                          fontSize: 12.5,
                          color: AppColors.primaryDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _title,
                  style: AppTextStyle.titleSmall.copyWith(fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: '标题（可留空）',
                    hintStyle: AppTextStyle.titleSmall.copyWith(
                        fontSize: 15, color: AppColors.textHint),
                  ),
                ),
                const Divider(height: 18),
                TextField(
                  controller: _content,
                  maxLines: null,
                  minLines: 6,
                  style: AppTextStyle.bodyMedium.copyWith(
                    fontSize: 13,
                    height: 1.7,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: '今天吃了什么？感觉怎么样…',
                    hintStyle: AppTextStyle.bodyMedium.copyWith(
                        fontSize: 13, color: AppColors.textHint),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── 图片 ──
          SectionTitle(
            title: '配图',
            action: _images.isEmpty ? null : '${_images.length} 张',
          ),
          const SizedBox(height: 8),
          if (_images.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String name in _images) _thumb(name),
              ],
            ),
          if (_images.isNotEmpty) const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addImage,
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
            label: const Text('从相册添加'),
          ),
          const SizedBox(height: 16),
          GreenButton(text: _saving ? '保存中…' : '保存', onTap: _saving ? null : _save),
        ],
      ),
    );
  }

  Widget _thumb(String name) {
    return FutureBuilder<String>(
      future: NoteImageStore.pathOf(name),
      builder: (BuildContext c, AsyncSnapshot<String> snap) {
        final String? path = snap.data;
        return Stack(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 84,
                height: 84,
                child: path == null
                    ? Container(color: AppColors.divider)
                    : Image.file(
                        File(path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.divider,
                          child: const Icon(Icons.broken_image_outlined,
                              size: 20, color: AppColors.textHint),
                        ),
                      ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: GestureDetector(
                onTap: () => _removeImage(name),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close,
                      size: 11, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
