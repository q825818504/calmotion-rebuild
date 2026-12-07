import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../ai/ai_client.dart';
import '../../ai/ai_provider.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../view_model/hot_model.dart';
import '../../widget/app_card.dart';

/// AI 拍照识食 —— 对应原工程 `pages/hot/food_sport/ai_food/*`
///
/// 流程：选图 → 多模态请求（已接入的任一 OpenAI 兼容供应商）→
/// 解析 JSON → 用户确认/改份量 → 写进当天饮食。
///
/// 需要供应商的模型支持图片输入（openAI 兼容的 `image_url`）。
class AiFoodPhotoPage extends StatefulWidget {
  const AiFoodPhotoPage({super.key, this.initialPeriod = 2});

  final int initialPeriod;

  @override
  State<AiFoodPhotoPage> createState() => _AiFoodPhotoPageState();
}

class _AiFoodPhotoPageState extends State<AiFoodPhotoPage> {
  late int _period = widget.initialPeriod;
  File? _file;
  String _b64 = '';
  bool _busy = false;
  String _error = '';
  List<_ParsedItem> _items = const <_ParsedItem>[];

  static const List<String> _periods = <String>['早餐', '午餐', '晚餐', '加餐'];

  static const String _prompt = '''
你是食物识别助手。识别图片里的食物，按下面的 JSON 返回，不要输出任何其他文字：
{"items":[{"name":"食物名","gram":150,"calorie":174,"carb":38.9,"protein":3.9,"fat":0.5}]}
说明：
- name 用中文常见叫法
- gram 是估算克数（整数）
- calorie 是这份食物的总热量（kcal，按 gram 算）
- carb/protein/fat 是这份食物的三大营养素克数
- 如果有多个食物，各列一条
- 无法识别时返回 {"items":[]}
''';

  Future<void> _pick(ImageSource src) async {
    try {
      final XFile? f = await ImagePicker().pickImage(
        source: src,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (f == null) return;
      final List<int> bytes = await f.readAsBytes();
      if (!mounted) return;
      setState(() {
        _file = File(f.path);
        _b64 = base64Encode(bytes);
        _items = const <_ParsedItem>[];
        _error = '';
      });
    } catch (e) {
      _toast('选图失败：$e', error: true);
    }
  }

  Future<void> _recognize() async {
    if (_b64.isEmpty) {
      _toast('先选择一张食物照片', error: true);
      return;
    }
    final AiProvider p = AiProvider.load();
    if (!p.configured) {
      setState(() {
        _error = '还没有配置 AI 供应商。\n'
            '请到「我的 → AI 供应商」填写端点、密钥与模型，'
            '并确认该模型支持图片输入。';
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      final String raw = await AiClient(p).chat(<ChatMessage>[
        ChatMessage.image(_prompt, _b64),
      ]);
      final List<_ParsedItem> parsed = _parse(raw);
      if (!mounted) return;
      setState(() {
        _items = parsed;
        _error = parsed.isEmpty ? '模型没有识别出食物。\n原始返回：${_short(raw)}' : '';
      });
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _short(String s) =>
      s.trim().length > 200 ? '${s.trim().substring(0, 200)}…' : s.trim();

  /// 从模型输出里抠出 JSON
  List<_ParsedItem> _parse(String raw) {
    final int i = raw.indexOf('{');
    final int j = raw.lastIndexOf('}');
    if (i < 0 || j <= i) return const <_ParsedItem>[];
    try {
      final dynamic j2 = jsonDecode(raw.substring(i, j + 1));
      if (j2 is! Map) return const <_ParsedItem>[];
      final dynamic list = j2['items'];
      if (list is! List) return const <_ParsedItem>[];
      final List<_ParsedItem> out = <_ParsedItem>[];
      for (final dynamic e in list) {
        if (e is! Map) continue;
        final String name = (e['name'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        out.add(_ParsedItem(
          name: name,
          gram: _num(e['gram'], 100),
          calorie: _num(e['calorie'], 0),
          carb: _num(e['carb'], 0),
          protein: _num(e['protein'], 0),
          fat: _num(e['fat'], 0),
        ));
      }
      return out;
    } catch (_) {
      return const <_ParsedItem>[];
    }
  }

  double _num(dynamic v, double def) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? def;
  }

  Future<void> _record() async {
    if (_items.isEmpty) return;
    final model = context.read<HotModel>();
    for (final _ParsedItem it in _items) {
      await model.addFoodRecord(
        foodId: 0,
        foodName: it.name,
        period: _period,
        calorie: it.calorie,
        carbohydrate: it.carb,
        protein: it.protein,
        fat: it.fat,
        gram: it.gram,
      );
    }
    if (!mounted) return;
    _toast('已记录 ${_items.length} 条');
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
        title: const Text('AI 拍照识食'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          // ── 餐次 ──
          Row(
            children: <Widget>[
              Text('记到', style: AppTextStyle.label.copyWith(fontSize: 11.5)),
              const SizedBox(width: 8),
              for (int i = 1; i <= 4; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => setState(() => _period = i),
                    behavior: HitTestBehavior.opaque,
                    child: PillTag(
                      text: _periods[i - 1],
                      color: _period == i
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── 图片 ──
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: <Widget>[
                if (_file == null)
                  Container(
                    height: 180,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.restaurant_outlined,
                            size: 34, color: AppColors.textHint),
                        const SizedBox(height: 8),
                        Text('拍一张或从相册选一张食物照片',
                            style: AppTextStyle.caption.copyWith(fontSize: 11)),
                      ],
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_file!, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _pick(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined, size: 16),
                        label: const Text('拍照'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            _busy ? null : () => _pick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined, size: 16),
                        label: const Text('相册'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          GreenButton(
            text: _busy ? '识别中…' : '开始识别',
            onTap: _busy ? null : _recognize,
          ),
          const SizedBox(height: 14),

          if (_error.isNotEmpty)
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.error_outline,
                      size: 15, color: AppColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error,
                      style: AppTextStyle.caption.copyWith(
                        fontSize: 10.5,
                        height: 1.6,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (_items.isNotEmpty) ...<Widget>[
            SectionTitle(
              title: '识别结果',
              action: '合计 ${_items.fold<double>(0, (double a, _ParsedItem b) => a + b.calorie).toStringAsFixed(0)} kcal',
            ),
            const SizedBox(height: 8),
            for (final _ParsedItem it in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(it.name,
                                style: AppTextStyle.titleSmall
                                    .copyWith(fontSize: 13)),
                          ),
                          Text(
                            '${it.calorie.toStringAsFixed(0)} kcal',
                            style: AppTextStyle.label.copyWith(
                              fontSize: 12,
                              color: AppColors.primaryDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${it.gram.toStringAsFixed(0)}g · '
                        '碳 ${it.carb.toStringAsFixed(1)} '
                        '蛋 ${it.protein.toStringAsFixed(1)} '
                        '脂 ${it.fat.toStringAsFixed(1)}',
                        style:
                            AppTextStyle.caption.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            GreenButton(text: '记录到${_periods[_period - 1]}', onTap: _record),
          ],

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
                    '识别用的是你在「AI 供应商」里配置的模型，'
                    '需要该模型支持图片输入（如 OpenCode Go 的 deepseek-v4.1-flash / kimi-k3.1-pro）。\n'
                    '识别结果由模型估算，克数与热量可能有偏差，记录前建议核对一下。\n'
                    '图片只在本次请求里发送，不做本地保存。',
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.65,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParsedItem {
  const _ParsedItem({
    required this.name,
    required this.gram,
    required this.calorie,
    required this.carb,
    required this.protein,
    required this.fat,
  });

  final String name;
  final double gram;
  final double calorie;
  final double carb;
  final double protein;
  final double fat;
}
