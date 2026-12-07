import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/text_style.dart';
import '../../../local/local_repository.dart';
import '../../../view_model/profile_model.dart';
import '../../../widget/app_card.dart';
import '../../../bean/body_data.dart';

/// 数据报告页 — 对应原工程 `lib/pages/hot/report/page_report.dart`。
///
/// 入口：首页日期栏右侧「报告」（`frag_hot.dart` → `ReportPage`）。
/// 周报 7 根柱子 / 月报 30 根柱子，均由本地示例数据绘制。
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  static const List<String> _tabs = <String>['周报', '月报'];
  static const List<String> _weekLabels = <String>[
    '一',
    '二',
    '三',
    '四',
    '五',
    '六',
    '日',
  ];
  static const List<MapEntry<String, String>> _badges =
      <MapEntry<String, String>>[
    MapEntry<String, String>('健康新芽', 'assets/images/3.0x/badge/DIET_3.png'),
    MapEntry<String, String>('饮食达人', 'assets/images/3.0x/badge/DIET_7.png'),
    MapEntry<String, String>('运动新芽', 'assets/images/3.0x/badge/SPORT_3.png'),
    MapEntry<String, String>(
        '轻盈进阶', 'assets/images/3.0x/badge/WEIGHT_LOSS_1.png'),
  ];
  static const String _weekSummary =
      '这一周你在健身与饮食管理上都迈出了坚实的步伐！每一次运动的坚持、每一餐健康的饮食选择，'
      '都是你对自己最好的投资。身体的改变需要时间，但每一个数据都在记录你的进步。'
      '保持节奏，科学饮食，积极运动，好身材正在悄悄向你靠近。你已经比昨天更好了！';
  static const SizedBox _gap = SizedBox(height: 12);

  final LocalRepository _repo = LocalRepository.I;

  /// 0 = 周报，1 = 月报
  int _scale = 0;

  /// 每日热量预算：来自本地档案（未设置时兜底 1650）
  double get _budget {
    final double b = context.read<ProfileModel>().profile.caloriePlan;
    return b <= 0 ? 1650 : b;
  }

  List<double> get _weekValues => _repo.weekCalories();

  /// 月报改为「近 30 天」，避免每月 1 号打开时几乎全空
  List<double> get _monthValues => _repo.dailyCalories(days: 30);

  List<double> get _values => _scale == 0 ? _weekValues : _monthValues;

  List<String> get _labels => _scale == 0 ? _weekLabels : _recentDateLabels();

  /// 近 30 天的 MM-DD 标签
  List<String> _recentDateLabels() {
    final DateTime now = DateTime.now();
    return List<String>.generate(30, (int i) {
      final DateTime d = now.subtract(Duration(days: 29 - i));
      return '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    });
  }

  List<double> get _burns => _scale == 0
      ? _repo.weekBurns()
      : _repo.dailyBurns(days: _monthValues.length);

  String get _summary =>
      _scale == 0 ? _weekSummary : _weekSummary.replaceFirst('这一周', '这一个月');

  /// 只统计"有记录"的日子，避免未到的日期把平均值拉低
  int get _recordedDays => _repo.recordedDays(_values);

  double get _averageIntake {
    final List<double> v = _values.where((double x) => x > 0).toList();
    if (v.isEmpty) return 0;
    return v.reduce((double a, double b) => a + b) / v.length;
  }

  double get _averageBurn {
    final List<double> b = _burns.where((double x) => x > 0).toList();
    if (b.isEmpty) return 0;
    return b.reduce((double a, double c) => a + c) / b.length;
  }

  int get _onTargetDays => _repo.achievedDays(_values, _budget);

  bool get _hasData => _recordedDays > 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('数据报告'),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        titleTextStyle: AppTextStyle.titleMedium,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: <Widget>[
          _segment(),
          _gap,
          if (_scale == 1) ...<Widget>[
            _monthStats(),
            const SizedBox(height: 12),
          ],
          _chartCard(),
          _gap,
          _metricRow(),
          _gap,
          _summaryCard(),
          _gap,
          _badgeCard(),
          _gap,
          _sampleTip(),
        ],
      ),
    );
  }

  // ── 周报 / 月报 分段 ──────────────────────────────────────────
  Widget _segment() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _tabs.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _scale = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _scale == i ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(_tabs[i],
                      style: AppTextStyle.label.copyWith(
                        color: _scale == i
                            ? AppColors.textOnPrimary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── 热量柱状图 ────────────────────────────────────────────────
  /// 月报统计：总摄入 / 平均 / 达标 / 运动消耗 / 体重变化
  Widget _monthStats() {
    final List<double> vals = _monthValues;
    final double total = vals.fold<double>(0, (double a, double b) => a + b);
    final int days = vals.where((double v) => v > 0).length;
    final double avg = days == 0 ? 0 : total / days;
    final double budget = context.read<ProfileModel>().profile.caloriePlan;
    final int achieved =
        vals.where((double v) => v > 0 && v <= budget * 1.05).length;
    final double burn = _repo.dailyBurns(days: 30).fold<double>(0, (double a, double b) => a + b);
    final List<BodyData> body = _repo.bodyRecords();
    String weightChange = '—';
    if (body.length >= 2) {
      final double first = body.first.weight;
      final double last = body.last.weight;
      final double d = last - first;
      weightChange = '${d > 0 ? '+' : ''}${d.toStringAsFixed(1)} kg';
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('近 30 天',
                  style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
              const SizedBox(width: 6),
              PillTag(text: '$days 天有记录', color: AppColors.primary),
              const Spacer(),
              Text(
                '达标 $achieved 天',
                style: AppTextStyle.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              _monthMetric('总摄入', total.toStringAsFixed(0), 'kcal'),
              _monthMetric('日均', avg.toStringAsFixed(0), 'kcal'),
              _monthMetric('运动消耗', burn.toStringAsFixed(0), 'kcal'),
              _monthMetric('体重变化', weightChange, ''),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthMetric(String label, String value, String unit) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleSmall.copyWith(
                    fontSize: 14,
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (unit.isNotEmpty) ...<Widget>[
                const SizedBox(width: 2),
                Text(unit,
                    style: AppTextStyle.caption.copyWith(fontSize: 8.5)),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
        ],
      ),
    );
  }

  Widget _chartCard() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: _scale == 0 ? '本周热量' : '本月热量',
            icon: Icons.bar_chart_rounded,
            action: '预算 ${_budget.toStringAsFixed(0)} kcal',
          ),
          const SizedBox(height: 10),
          if (!_hasData)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.info_outline,
                      size: 13, color: AppColors.textHint),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '这个周期还没有记录，先去首页记一餐吧',
                      style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 172,
            // 月报 31 根柱在窄屏上会挤成一团，改为横向可滚动
            child: _scale == 0
                ? CustomPaint(
                    painter: _BarChartPainter(
                        values: _values, labels: _labels, budget: _budget),
                    child: const SizedBox.expand(),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      width: math.max(
                        MediaQuery.of(context).size.width - 56,
                        _values.length * 17.0,
                      ),
                      height: 172,
                      child: CustomPaint(
                        painter: _BarChartPainter(
                            values: _values, labels: _labels, budget: _budget),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Text('红色柱表示当日摄入超过 ${_budget.toStringAsFixed(0)} kcal 预算',
              style: AppTextStyle.caption),
        ],
      ),
    );
  }

  // ── 三宫格指标 ────────────────────────────────────────────────
  Widget _metricRow() {
    return Row(
      children: <Widget>[
        Expanded(
          child: _metric('平均摄入', _averageIntake.toStringAsFixed(0), 'kcal',
              AppColors.primary, Icons.local_fire_department_outlined),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metric('平均消耗', _averageBurn.toStringAsFixed(0), 'kcal',
              AppColors.fat, Icons.directions_run_rounded),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metric('达标天数', '$_onTargetDays', '天', AppColors.info,
              Icons.verified_outlined),
        ),
      ],
    );
  }

  Widget _metric(
      String label, String value, String unit, Color color, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(children: <InlineSpan>[
              TextSpan(
                  text: value,
                  style: AppTextStyle.numberSmall
                      .copyWith(fontSize: 17, color: color)),
              TextSpan(
                  text: ' $unit',
                  style: AppTextStyle.caption.copyWith(fontSize: 9)),
            ]),
            maxLines: 1,
          ),
          const SizedBox(height: 3),
          Text(label, style: AppTextStyle.caption, maxLines: 1),
        ],
      ),
    );
  }

  // ── 周期总结 ──────────────────────────────────────────────────
  Widget _summaryCard() {
    return AppCard(
      color: AppColors.primaryWash,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Image.asset('assets/images/3.0x/report_bubble.png',
                  width: 20, height: 20, fit: BoxFit.contain),
              const SizedBox(width: 6),
              Text(_scale == 0 ? '本周总结' : '本月总结',
                  style: AppTextStyle.titleSmall
                      .copyWith(color: AppColors.primaryDeep)),
              const Spacer(),
              PillTag(
                  text: _scale == 0 ? '7 天' : '30 天',
                  color: AppColors.primaryDeep),
            ],
          ),
          const SizedBox(height: 8),
          Text(_summary,
              style: AppTextStyle.bodySmall.copyWith(
                height: 1.7,
                color: AppColors.textSecondary,
              )),
        ],
      ),
    );
  }

  // ── 徽章墙 ────────────────────────────────────────────────────
  Widget _badgeCard() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
              title: '徽章墙',
              icon: Icons.military_tech_outlined,
              action: '共 4 枚'),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final MapEntry<String, String> badge in _badges)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          badge.value,
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (BuildContext _, Object __, StackTrace? ___) =>
                                  const Icon(Icons.workspace_premium_rounded,
                                      size: 34, color: AppColors.warning),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(badge.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.caption.copyWith(
                              fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 示例提示条 ────────────────────────────────────────────────
  Widget _sampleTip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryPale),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.info_outline_rounded,
              size: 15, color: AppColors.primaryDeep),
          const SizedBox(width: 6),
          Expanded(
            child: Text('当前为示例报告，请持续保持记录以生成统计',
                style: AppTextStyle.caption
                    .copyWith(color: AppColors.primaryDeep)),
          ),
        ],
      ),
    );
  }
}

/// 热量柱状图绘制：柱色随是否超预算切换，底部日期标签按密度抽稀。
class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.values,
    required this.labels,
    required this.budget,
  });

  final List<double> values;
  final List<String> labels;
  final double budget;

  static const double _topPad = 12;
  static const double _bottomPad = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) return;
    final double chartHeight = size.height - _topPad - _bottomPad;
    if (chartHeight <= 0) return;

    double maxValue = budget;
    for (final double value in values) {
      if (value > maxValue) maxValue = value;
    }
    maxValue *= 1.12;

    final double baseline = _topPad + chartHeight;
    final double slot = size.width / values.length;
    final double barWidth = math.min(slot * 0.56, 16.0);
    final double radius = barWidth / 2;

    final Paint axis = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, baseline), Offset(size.width, baseline), axis);

    final double budgetY = baseline - chartHeight * (budget / maxValue);
    _drawDashedLine(canvas, Offset(0, budgetY), Offset(size.width, budgetY));

    final TextPainter painter =
        TextPainter(textDirection: TextDirection.ltr, maxLines: 1);

    for (int i = 0; i < values.length; i++) {
      final double value = values[i];
      final bool over = value > budget;
      final double height = math.max(chartHeight * (value / maxValue), 2.0);
      final double left = slot * i + (slot - barWidth) / 2;
      final double top = baseline - height;

      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          left,
          top,
          left + barWidth,
          top + height,
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomLeft: const Radius.circular(2),
          bottomRight: const Radius.circular(2),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: over
                ? <Color>[
                    AppColors.error,
                    AppColors.error.withValues(alpha: 0.6)
                  ]
                : <Color>[AppColors.primaryLight, AppColors.primary],
          ).createShader(Rect.fromLTWH(left, top, barWidth, height)),
      );

      if (!_showLabel(i)) continue;
      painter
        ..text = TextSpan(
          text: labels.length > i ? labels[i] : '',
          style: TextStyle(
              fontFamily: AppTextStyle.fontPrimary,
              fontSize: values.length > 10 ? 8 : 9,
              height: 1.1,
              color: AppColors.textHint),
        )
        ..layout(maxWidth: 44);
      painter.paint(
          canvas, Offset(slot * i + (slot - painter.width) / 2, baseline + 5));
    }
  }

  /// 周报全部显示；月报只显示 1 号、每 5 天与最后一天，避免重叠。
  bool _showLabel(int index) =>
      values.length <= 10 ||
      index == 0 ||
      (index + 1) % 5 == 0 ||
      index == values.length - 1;

  void _drawDashedLine(Canvas canvas, Offset from, Offset to) {
    final Paint paint = Paint()
      ..color = AppColors.dividerDark
      ..strokeWidth = 1;
    double x = from.dx;
    while (x < to.dx) {
      canvas.drawLine(
          Offset(x, from.dy), Offset(math.min(x + 4, to.dx), from.dy), paint);
      x += 8;
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.labels != labels ||
      oldDelegate.budget != budget;
}
