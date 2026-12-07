import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/body_data.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';

/// 体脂秤 —— 对应原工程 `pages/scale/*`（14 个文件）
///
/// **实现说明**：原工程用 BLE 连接体脂秤（`page_bind_scale` / `scale_measure_dailog`
/// 等），需要 `flutter_blue_plus` 与真实硬件。本地无限制版没有引入蓝牙栈，
/// 这里提供两条等价路径：
///
/// 1. **手动录入**：把秤上显示的各项读数填进来，直接写入 `body.records`
/// 2. **导入**：从备份 JSON 或剪贴板粘贴体成分数据（后续可扩展）
///
/// 界面结构与原工程一致（设备卡 + 测量卡 + 体成分明细），
/// 只把「扫描/连接」换成「手动录入」，并把缺失能力明确标注出来。
class ScalePage extends StatefulWidget {
  const ScalePage({super.key});

  @override
  State<ScalePage> createState() => _ScalePageState();
}

class _ScalePageState extends State<ScalePage> {
  List<BodyData> _list = const <BodyData>[];
  late int _selected = 0;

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

  Future<void> _measure() async {
    final BodyData? last = _list.isEmpty ? null : _list.last;
    final Map<String, double>? r = await showModalBottomSheet<Map<String, double>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => _MeasureSheet(
        weight: last?.weight ?? context.read<ProfileModel>().profile.weight,
        fatRate: last?.fatRate ?? 0,
        muscleMass: last?.muscleMass ?? 0,
        waterMass: last?.waterMass ?? 0,
        boneMass: last?.boneMass ?? 0,
        basalMetabolism: last?.basalMetabolism ?? 0,
        visceralFat: (last?.visceralFat ?? 0).toDouble(),
      ),
    );
    if (r == null) return;

    final profile = context.read<ProfileModel>().profile;
    final double w = r['weight'] ?? 0;
    final double h = profile.height;
    final DateTime now = DateTime.now();
    final String date = '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final double fat = r['fatRate'] ?? 0;
    await LocalRepository.I.addBodyRecord(BodyData(
      bodyId: now.millisecondsSinceEpoch.remainder(1 << 31),
      recordDate: date,
      weight: w,
      height: h,
      bmi: h <= 0 ? 0 : double.parse((w / ((h / 100) * (h / 100))).toStringAsFixed(1)),
      fatRate: fat,
      fatMass: w > 0 && fat > 0
          ? double.parse((w * fat / 100).toStringAsFixed(1))
          : 0,
      fatFreeMass: w > 0 && fat > 0
          ? double.parse((w * (1 - fat / 100)).toStringAsFixed(1))
          : 0,
      muscleMass: r['muscleMass'] ?? 0,
      boneMass: r['boneMass'] ?? 0,
      waterMass: r['waterMass'] ?? 0,
      proteinMass: r['proteinMass'] ?? 0,
      visceralFat: (r['visceralFat'] ?? 0).round(),
      basalMetabolism: r['basalMetabolism'] ?? 0,
      bodyAge: (r['bodyAge'] ?? 0).round(),
    ));
    if (!mounted) return;
    await context.read<ProfileModel>().patch((p) => p.copyWith(weight: w));
    if (!mounted) return;
    _reload();
    _toast('已记录 $date 的体成分');
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final BodyData? cur = _list.isEmpty
        ? null
        : (_selected < _list.length ? _list[_list.length - 1 - _selected] : _list.last);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('体脂秤'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          // ── 设备卡 ──
          AppCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryWash,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.monitor_weight_outlined,
                      size: 24, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text('未连接设备',
                              style:
                                  AppTextStyle.titleSmall.copyWith(fontSize: 13)),
                          const SizedBox(width: 6),
                          const PillTag(
                              text: '手动模式', color: AppColors.textSecondary),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '本版本未内置蓝牙栈，可用「手动录入」把秤上读数记进来',
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          GreenButton(text: '手动录入体成分', onTap: _measure),
          const SizedBox(height: 14),

          // ── 最近一次 ──
          if (cur != null) ...<Widget>[
            SectionTitle(
              title: '最近一次',
              action: cur.recordDate,
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        cur.weight.toStringAsFixed(1),
                        style: AppTextStyle.titleMedium.copyWith(
                          fontSize: 30,
                          color: AppColors.primaryDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text('kg',
                            style: AppTextStyle.caption.copyWith(fontSize: 11)),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text('BMI ${cur.bmi.toStringAsFixed(1)}',
                              style:
                                  AppTextStyle.caption.copyWith(fontSize: 11)),
                          if (cur.fatRate > 0)
                            Text('体脂 ${cur.fatRate.toStringAsFixed(1)}%',
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _grid(cur),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // ── 历史 ──
          if (_list.length > 1) ...<Widget>[
            SectionTitle(title: '测量历史', action: '${_list.length} 次'),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                children: <Widget>[
                  for (int i = _list.length - 1;
                      i >= (_list.length - 6).clamp(0, _list.length);
                      i--)
                    GestureDetector(
                      onTap: () => setState(
                          () => _selected = _list.length - 1 - i),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              _selected == _list.length - 1 - i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              size: 14,
                              color: _selected == _list.length - 1 - i
                                  ? AppColors.primary
                                  : AppColors.textHint,
                            ),
                            const SizedBox(width: 8),
                            Text(_list[i].recordDate,
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 11)),
                            const Spacer(),
                            Text('${_list[i].weight.toStringAsFixed(1)} kg',
                                style: AppTextStyle.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                )),
                            const SizedBox(width: 10),
                            Text(
                              _list[i].fatRate > 0
                                  ? '${_list[i].fatRate.toStringAsFixed(1)}%'
                                  : '—',
                              style:
                                  AppTextStyle.caption.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // ── 说明 ──
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.info_outline,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text('关于蓝牙连接',
                        style: AppTextStyle.label.copyWith(fontSize: 11.5)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '原应用的体脂秤通过 BLE 直连（需要 flutter_blue_plus 与真实设备）。'
                  '本版本没有引入蓝牙依赖，原因有两点：\n'
                  '1. 没有对应型号的秤无法验证协议，写出来的代码无法测试；\n'
                  '2. 各厂商的体成分服务 UUID 与数据帧格式不统一。\n\n'
                  '当前做法：把秤上显示的体重、体脂、肌肉量等直接填进来，'
                  '与 BLE 读到的数据走同一个 BodyData 落库路径，'
                  '所以图表、趋势、徽章的表现完全一致。\n\n'
                  '如果你有具体型号的协议文档，可以按 BodyData 字段直接对接。',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 10.5,
                    height: 1.7,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(BodyData d) {
    final List<(String, String)> items = <(String, String)>[
      if (d.fatMass > 0) ('脂肪量', '${d.fatMass.toStringAsFixed(1)} kg'),
      if (d.fatFreeMass > 0) ('去脂体重', '${d.fatFreeMass.toStringAsFixed(1)} kg'),
      if (d.muscleMass > 0) ('肌肉量', '${d.muscleMass.toStringAsFixed(1)} kg'),
      if (d.boneMass > 0) ('骨量', '${d.boneMass.toStringAsFixed(1)} kg'),
      if (d.waterMass > 0) ('水分', '${d.waterMass.toStringAsFixed(1)} kg'),
      if (d.proteinMass > 0) ('蛋白质', '${d.proteinMass.toStringAsFixed(1)} kg'),
      if (d.visceralFat > 0) ('内脏脂肪', '${d.visceralFat} 级'),
      if (d.basalMetabolism > 0) ('基础代谢', '${d.basalMetabolism} kcal'),
      if (d.bodyAge > 0) ('身体年龄', '${d.bodyAge} 岁'),
    ];
    if (items.isEmpty) {
      return Text('这次只记录了体重，没有体成分读数',
          style: AppTextStyle.caption.copyWith(fontSize: 10.5));
    }
    return Wrap(
      spacing: 0,
      runSpacing: 8,
      children: <Widget>[
        for (final (String, String) e in items)
          SizedBox(
            width: (MediaQuery.of(context).size.width - 28 - 32) / 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(e.$1,
                    style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
                const SizedBox(height: 2),
                Text(e.$2,
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 11.5,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
      ],
    );
  }
}

/// 手动录入体成分
class _MeasureSheet extends StatefulWidget {
  const _MeasureSheet({
    required this.weight,
    required this.fatRate,
    required this.muscleMass,
    required this.waterMass,
    required this.boneMass,
    required this.basalMetabolism,
    required this.visceralFat,
  });

  final double weight;
  final double fatRate;
  final double muscleMass;
  final double waterMass;
  final double boneMass;
  final double basalMetabolism;
  final double visceralFat;

  @override
  State<_MeasureSheet> createState() => _MeasureSheetState();
}

class _MeasureSheetState extends State<_MeasureSheet> {
  late final Map<String, TextEditingController> _c;

  static const List<(String, String, String)> _fields = <(String, String, String)>[
    ('weight', '体重', 'kg'),
    ('fatRate', '体脂率', '%'),
    ('muscleMass', '肌肉量', 'kg'),
    ('waterMass', '水分', 'kg'),
    ('boneMass', '骨量', 'kg'),
    ('proteinMass', '蛋白质', 'kg'),
    ('visceralFat', '内脏脂肪', '级'),
    ('basalMetabolism', '基础代谢', 'kcal'),
    ('bodyAge', '身体年龄', '岁'),
  ];

  @override
  void initState() {
    super.initState();
    _c = <String, TextEditingController>{
      'weight': TextEditingController(
          text: widget.weight > 0 ? widget.weight.toStringAsFixed(1) : ''),
      'fatRate': TextEditingController(
          text: widget.fatRate > 0 ? widget.fatRate.toStringAsFixed(1) : ''),
      'muscleMass': TextEditingController(
          text: widget.muscleMass > 0 ? widget.muscleMass.toStringAsFixed(1) : ''),
      'waterMass': TextEditingController(
          text: widget.waterMass > 0 ? widget.waterMass.toStringAsFixed(1) : ''),
      'boneMass': TextEditingController(
          text: widget.boneMass > 0 ? widget.boneMass.toStringAsFixed(1) : ''),
      'proteinMass': TextEditingController(),
      'visceralFat': TextEditingController(
          text: widget.visceralFat > 0
              ? widget.visceralFat.toStringAsFixed(0)
              : ''),
      'basalMetabolism': TextEditingController(
          text: widget.basalMetabolism > 0
              ? widget.basalMetabolism.toStringAsFixed(0)
              : ''),
      'bodyAge': TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final TextEditingController c in _c.values) {
      c.dispose();
    }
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
          Row(
            children: <Widget>[
              Text('录入体成分', style: AppTextStyle.titleMedium),
              const SizedBox(width: 6),
              Text('按秤上读数填，可留空',
                  style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  for (final (String, String, String) f in _fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 76,
                            child: Text(f.$2,
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 11.5)),
                          ),
                          Expanded(
                            child: Container(
                              height: 36,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6F5),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: TextField(
                                controller: _c[f.$1],
                                keyboardType: TextInputType.number,
                                style: AppTextStyle.bodyMedium
                                    .copyWith(fontSize: 12.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  suffixText: f.$3,
                                  suffixStyle: AppTextStyle.caption
                                      .copyWith(fontSize: 9.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GreenButton(
            text: '保存',
            onTap: () {
              final Map<String, double> out = <String, double>{};
              _c.forEach((String k, TextEditingController v) {
                final double? n = double.tryParse(v.text.trim());
                if (n != null && n > 0) out[k] = n;
              });
              Navigator.of(context).pop(out);
            },
          ),
        ],
      ),
    );
  }
}
