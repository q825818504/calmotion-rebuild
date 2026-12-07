import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/Profile.dart';
import '../../bean/body_data.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';
import 'page_body_list.dart';

/// 身体数据 —— 对应原工程 `lib/pages/body/frag_body.dart`
/// + `body_line_area.dart` + `line_point_view.dart` + `bmi_view.dart`。
///
/// 本地版：数据来自 `LocalRepository.bodyRecords()`，不联网。
class BodyDataPage extends StatefulWidget {
  const BodyDataPage({super.key});

  @override
  State<BodyDataPage> createState() => _BodyDataPageState();
}

class _BodyDataPageState extends State<BodyDataPage> {
  final LocalRepository _repo = LocalRepository.I;

  List<BodyData> _records = const <BodyData>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() => _records = _repo.bodyRecords());
  }

  Future<void> _addRecord() async {
    final Profile p = context.read<ProfileModel>().profile;
    final TextEditingController weight =
        TextEditingController(text: p.weight.toStringAsFixed(1));
    final TextEditingController fat = TextEditingController(
        text: p.bmi > 0 ? (p.bmi * 0.6).toStringAsFixed(1) : '');

    final bool? ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.of(c).viewInsets.bottom + 18,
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
            Text('记录体重', style: AppTextStyle.titleMedium),
            const SizedBox(height: 4),
            Text(
              '记录日期：${DateTime.now().year}-'
              '${DateTime.now().month.toString().padLeft(2, '0')}-'
              '${DateTime.now().day.toString().padLeft(2, '0')}',
              style: AppTextStyle.caption,
            ),
            const SizedBox(height: 14),
            _Input(
              label: '体重',
              controller: weight,
              suffix: 'kg',
              decimal: true,
            ),
            const SizedBox(height: 10),
            _Input(
              label: '体脂率',
              controller: fat,
              suffix: '%',
              decimal: true,
            ),
            const SizedBox(height: 18),
            GreenButton(text: '保存记录', onTap: () => Navigator.of(c).pop(true)),
          ],
        ),
      ),
    );

    if (ok != true || !mounted) return;
    final double w = double.tryParse(weight.text.trim()) ?? p.weight;
    final double f = double.tryParse(fat.text.trim()) ?? 0;
    final double h = p.height;
    final double bmi = h <= 0 ? 0 : w / ((h / 100) * (h / 100));
    final DateTime now = DateTime.now();
    final String date = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    // 同一天只保留一条：已有记录时明确告知会被覆盖，而不是静默顶掉
    BodyData? existing;
    for (final BodyData r in _repo.bodyRecords()) {
      if (r.recordDate == date) {
        existing = r;
        break;
      }
    }
    if (existing != null && mounted) {
      final BodyData old = existing;
      final bool? overwrite = await showDialog<bool>(
        context: context,
        builder: (BuildContext c) => AlertDialog(
          title: const Text('覆盖今天的记录'),
          content: Text(
            '今天已经记录过 ${old.weight.toStringAsFixed(1)} kg，'
            '继续保存会覆盖这条记录。',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(true),
              child: const Text('覆盖'),
            ),
          ],
        ),
      );
      if (overwrite != true) return;
    }

    await _repo.addBodyRecord(BodyData(
      bodyId: now.millisecondsSinceEpoch.remainder(1 << 31),
      recordDate: date,
      weight: w,
      height: h,
      bmi: double.parse(bmi.toStringAsFixed(1)),
      fatRate: f,
      fatMass: bmi <= 0 ? 0 : double.parse((w * f / 100).toStringAsFixed(1)),
      fatFreeMass:
          bmi <= 0 ? 0 : double.parse((w * (1 - f / 100)).toStringAsFixed(1)),
    ));
    if (!mounted) return;
    // 同步档案体重，首页与小组件立即反映
    await context
        .read<ProfileModel>()
        .patch((Profile cur) => cur.copyWith(weight: w));
    if (!mounted) return;
    _load();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已记录体重')));
  }

  Future<void> _confirmDelete(BodyData r) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确认删除 ${r.recordDate} 的体重记录吗？'),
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
    await _repo.removeBodyRecord(r.recordDate);
    if (!mounted) return;
    _load();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已删除该条体重记录')));
  }

  /// 最近的体重序列（最多 30 条）
  List<double> get _series {
    final List<BodyData> l = _records.length > 30
        ? _records.sublist(_records.length - 30)
        : _records;
    return l.map((BodyData e) => e.weight).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileModel model = context.watch<ProfileModel>();
    final Profile p = model.profile;
    final BodyData? latest = _records.isEmpty ? null : _records.last;
    final double weight = latest?.weight ?? p.weight;
    final double bmi = latest?.bmi ?? p.bmi;
    final List<double> series = _series;

    final double delta =
        _records.length < 2 ? 0 : _records.last.weight - _records.first.weight;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('身体数据'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BodyListPage()),
              );
              if (!mounted) return;
              setState(() {});
            },
            child: const Text('全部记录'),
          ),
          TextButton.icon(
            onPressed: _addRecord,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('记录'),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 26),
        children: <Widget>[
          // 当前值
          AppCard(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _big(
                        '当前体重',
                        weight.toStringAsFixed(1),
                        'kg',
                        AppColors.primaryDeep,
                      ),
                    ),
                    Container(
                      width: 0.6,
                      height: 40,
                      color: AppColors.divider,
                    ),
                    Expanded(
                      child: _big(
                        'BMI',
                        bmi <= 0 ? '—' : bmi.toStringAsFixed(1),
                        p.bmiLevel,
                        AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    _small('目标体重', '${p.targetWeight.toStringAsFixed(1)} kg'),
                    _small('距目标',
                        '${(p.targetWeight - weight).abs().toStringAsFixed(1)} kg'),
                    _small('理想体重', '${p.idealWeight.toStringAsFixed(1)} kg'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 趋势
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionTitle(
                  title: '体重趋势',
                  icon: Icons.show_chart,
                  action: series.length > 1
                      ? '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} kg'
                      : null,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 150,
                  child: series.length < 2
                      ? Center(
                          child: Text(
                            '至少记录两次才能看到趋势',
                            style: AppTextStyle.caption,
                          ),
                        )
                      : CustomPaint(
                          painter: _WeightChartPainter(
                            series: series,
                            target: p.targetWeight,
                          ),
                          size: Size.infinite,
                        ),
                ),
                if (series.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        _records.length > 30
                            ? _records[_records.length - 30].recordDate
                            : _records.first.recordDate,
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5),
                      ),
                      Text(
                        _records.last.recordDate,
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 体成分
          if (latest != null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: '身体成分',
                    icon: Icons.accessibility_new,
                  ),
                  const SizedBox(height: 10),
                  _row('体脂率', '${latest.fatRate.toStringAsFixed(1)} %'),
                  _row('脂肪量', '${latest.fatMass.toStringAsFixed(1)} kg'),
                  _row('去脂体重', '${latest.fatFreeMass.toStringAsFixed(1)} kg'),
                  if (latest.muscleMass > 0)
                    _row('肌肉量', '${latest.muscleMass.toStringAsFixed(1)} kg'),
                  if (latest.waterMass > 0)
                    _row('水分', '${latest.waterMass.toStringAsFixed(1)} kg'),
                  if (latest.basalMetabolism > 0)
                    _row('基础代谢',
                        '${latest.basalMetabolism.toStringAsFixed(0)} kcal'),
                  _row('身高', '${p.height.toStringAsFixed(0)} cm'),
                ],
              ),
            ),
          const SizedBox(height: 12),

          // 记录列表
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionTitle(
                  title: '历史记录',
                  icon: Icons.history,
                  action: '${_records.length} 条',
                ),
                const SizedBox(height: 8),
                if (_records.isEmpty)
                  const EmptyView(
                    asset: 'assets/images/3.0x/jk_body_no_data.png',
                    text: '还没有体重记录',
                    height: 140,
                  )
                else
                  for (final BodyData r in _records.reversed.take(20))
                    GestureDetector(
                      onLongPress: () => _confirmDelete(r),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 84,
                              child: Text(
                                r.recordDate,
                                style:
                                    AppTextStyle.caption.copyWith(fontSize: 11),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${r.weight.toStringAsFixed(1)} kg',
                                style: AppTextStyle.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              'BMI ${r.bmi.toStringAsFixed(1)}',
                              style:
                                  AppTextStyle.caption.copyWith(fontSize: 10.5),
                            ),
                            if (r.fatRate > 0) ...<Widget>[
                              const SizedBox(width: 10),
                              Text(
                                '${r.fatRate.toStringAsFixed(1)}%',
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 10.5),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const AppCard(
            color: AppColors.primaryWash,
            child: Text(
              '根据《中国肥胖预防和控制蓝皮书》的体质指数判定标准，'
              'BMI <18.5为体重过低（消瘦）；BMI在18.5~23.9为正常体重；'
              'BMI在24.0~27.9为超重，BMI ≥28为肥胖。',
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

  Widget _big(String label, String value, String unit, Color color) => Column(
        children: <Widget>[
          Text(label, style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: value,
                  style: AppTextStyle.numberBig.copyWith(
                    fontSize: 26,
                    color: color,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: AppTextStyle.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _small(String label, String value) => Expanded(
        child: Column(
          children: <Widget>[
            Text(value, style: AppTextStyle.numberSmall.copyWith(fontSize: 14)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
          ],
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(label,
                  style: AppTextStyle.caption.copyWith(fontSize: 11.5)),
            ),
            Text(value,
                style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5)),
          ],
        ),
      );
}

class _Input extends StatelessWidget {
  const _Input({
    required this.label,
    required this.controller,
    this.suffix = '',
    this.decimal = false,
  });

  final String label;
  final TextEditingController controller;
  final String suffix;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(width: 64, child: Text(label, style: AppTextStyle.label)),
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: decimal
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.number,
                    style: AppTextStyle.bodyMedium,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Text(suffix, style: AppTextStyle.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 体重趋势折线 —— 对应原工程 `body_line_area.dart` / `line_point_view.dart`
class _WeightChartPainter extends CustomPainter {
  _WeightChartPainter({required this.series, required this.target});

  final List<double> series;
  final double target;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.length < 2) return;

    const double padL = 4, padR = 4, padT = 10, padB = 16;
    final double w = size.width - padL - padR;
    final double h = size.height - padT - padB;

    double minV = series.reduce(math.min);
    double maxV = series.reduce(math.max);
    if (target > 0) {
      minV = math.min(minV, target);
      maxV = math.max(maxV, target);
    }
    final double span = (maxV - minV) < 1 ? 1 : (maxV - minV);
    minV -= span * 0.12;
    maxV += span * 0.12;
    final double range = maxV - minV;

    Offset pt(int i, double v) => Offset(
          padL + w * (i / (series.length - 1)),
          padT + h * (1 - (v - minV) / range),
        );

    // 网格
    final Paint grid = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 0.6;
    for (int i = 0; i <= 3; i++) {
      final double y = padT + h * i / 3;
      canvas.drawLine(Offset(padL, y), Offset(padL + w, y), grid);
    }

    // 目标线
    if (target > 0) {
      final double y = padT + h * (1 - (target - minV) / range);
      final Paint dash = Paint()
        ..color = AppColors.warning.withValues(alpha: 0.7)
        ..strokeWidth = 1;
      double x = padL;
      while (x < padL + w) {
        canvas.drawLine(
            Offset(x, y), Offset(math.min(x + 5, padL + w), y), dash);
        x += 9;
      }
    }

    // 面积
    final Path area = Path()..moveTo(pt(0, series[0]).dx, padT + h);
    for (int i = 0; i < series.length; i++) {
      final Offset o = pt(i, series[i]);
      if (i == 0) {
        area.lineTo(o.dx, o.dy);
      } else {
        area.lineTo(o.dx, o.dy);
      }
    }
    area
      ..lineTo(pt(series.length - 1, series.last).dx, padT + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.primary.withValues(alpha: 0.22),
            AppColors.primary.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(padL, padT, w, h)),
    );

    // 折线
    final Path line = Path();
    for (int i = 0; i < series.length; i++) {
      final Offset o = pt(i, series[i]);
      if (i == 0) {
        line.moveTo(o.dx, o.dy);
      } else {
        line.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 数据点（最多标 30 个，避免密集）
    for (int i = 0; i < series.length; i++) {
      final Offset o = pt(i, series[i]);
      canvas.drawCircle(o, 2.4, Paint()..color = Colors.white);
      canvas.drawCircle(
        o,
        2.4,
        Paint()
          ..color = AppColors.primaryDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // 首尾数值
    void label(String text, Offset at, Alignment align) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: AppTextStyle.fontPrimary,
            fontSize: 9,
            color: AppColors.textHint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas,
          at - Offset(tp.width * (align == Alignment.topLeft ? 0 : 1), 0));
    }

    label(series.first.toStringAsFixed(1), pt(0, series.first),
        Alignment.topLeft);
    label(series.last.toStringAsFixed(1), pt(series.length - 1, series.last),
        Alignment.topRight);
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter old) =>
      old.series != series || old.target != target;
}
