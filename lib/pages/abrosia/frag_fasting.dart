import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../local/local_repository.dart';
import '../../small_widget/widget_sync.dart';
import '../../widget/app_card.dart';
import 'page_fasting_record.dart';

/// 断食 — 对应原工程 `lib/pages/abrosia/frag_fasting.dart`（底部第 4 个 tab）。
/// 顶部标题 + 历史入口；大圆环（CustomPainter 自绘）显示「已断食」计时与目标计划；
/// 断食 / 进食状态切换；计划 chips；本周断食记录；科普卡；重置断食（二次确认）。
class FastingFragment extends StatefulWidget {
  const FastingFragment({super.key});

  @override
  State<FastingFragment> createState() => _FastingFragmentState();
}

class _FastingFragmentState extends State<FastingFragment> {
  static const List<String> _plans = <String>[
    '16:8',
    '18:6',
    '20:4',
    '14:10',
    '12:12',
    '24:0',
    '36:12',
  ];

  static const List<String> _week = <String>['一', '二', '三', '四', '五', '六', '日'];

  DateTime? _startAt = DateTime.now()
      .subtract(const Duration(hours: 12, minutes: 34, seconds: 56));
  Duration _elapsed = const Duration(hours: 12, minutes: 34, seconds: 56);
  bool _running = true;
  String _plan = '16:8';
  final LocalRepository _repo = LocalRepository.I;

  /// 本周每日断食小时（周一 ~ 周日）
  List<double> _weekHours = List<double>.filled(7, 0);
  Timer? _timer;

  double get _targetHours => double.tryParse(_plan.split(':').first) ?? 16;

  double get _progress =>
      (_elapsed.inSeconds / (_targetHours * 3600)).clamp(0.0, 1.0);

  bool get _goalReached => _progress >= 1;

  String get _clock {
    final String h = _elapsed.inHours.toString().padLeft(2, '0');
    final String m =
        _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String s =
        _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String get _remain {
    final int left = (_targetHours * 3600).round() - _elapsed.inSeconds;
    if (left <= 0) return '已达成目标，可随时结束';
    final String h = (left ~/ 3600).toString().padLeft(2, '0');
    final String m = ((left % 3600) ~/ 60).toString().padLeft(2, '0');
    return '还差 $h:$m 达标';
  }

  @override
  void initState() {
    super.initState();
    // 先恢复进行中的断食（App 被杀掉后重启也能接着计时）
    _restoreState();
    _loadWeek(notify: false);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_running || _startAt == null) return;
      setState(() => _elapsed = DateTime.now().difference(_startAt!));
    });
  }

  /// 从本地恢复断食状态与计划
  void _restoreState() {
    final Map<String, dynamic> st = _repo.fastingState();
    final int state = (st['state'] as num?)?.toInt() ?? 0;
    final int startMs = (st['startAt'] as num?)?.toInt() ?? 0;
    final int planHours = (st['planHours'] as num?)?.toInt() ?? 16;
    _plan = '$planHours:${24 - planHours}';
    if (state == 1 && startMs > 0) {
      _running = true;
      _startAt = DateTime.fromMillisecondsSinceEpoch(startMs);
      _elapsed = DateTime.now().difference(_startAt!);
    } else {
      _running = false;
      _startAt = null;
      _elapsed = Duration.zero;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FastingRecordPage(
          fallbackPlan: _targetHours.toInt(),
        ),
      ),
    );
    if (!mounted) return;
    _loadWeek();
    if (mounted) setState(() {});
  }

  void _loadWeek({bool notify = true}) {
    final List<double> w = _repo.fastingWeek();
    if (!notify) {
      _weekHours = w;
      return;
    }
    if (!mounted) return;
    setState(() => _weekHours = w);
  }

  /// 历史入口：基于本周真实数据给出摘要
  void _historyToast() {
    final List<double> w = _weekHours;
    final double total = w.fold<double>(0, (double a, double b) => a + b);
    final int n = w.where((double h) => h > 0).length;
    if (n == 0) {
      _toast('本周还没有断食记录');
      return;
    }
    _toast('本周 $n 天有断食 · 平均 ${(total / n).toStringAsFixed(1)} 小时');
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(msg,
              style: AppTextStyle.bodyMedium.copyWith(color: Colors.white)),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  void _start() {
    setState(() {
      _running = true;
      _startAt = DateTime.now();
      _elapsed = Duration.zero;
    });
    // 落盘：App 被杀掉后重启仍能恢复计时
    _repo.saveFasting(
      state: 1,
      startAt: _startAt,
      planHours: _targetHours.toInt(),
    );
    // 同步「断食器」桌面小组件
    WidgetSync.updateFasting(
      state: 1,
      startAt: _startAt,
      planHours: _targetHours.toInt(),
    );
    _toast('断食已开始，建议坚持到 $_plan 目标时长');
  }

  void _finish() {
    final DateTime endedAt = DateTime.now();
    final DateTime? startedAt = _startAt;
    final double hours = _elapsed.inMinutes / 60.0;
    setState(() {
      _running = false;
      _startAt = null;
      _elapsed = Duration.zero;
    });
    // 状态落盘（不在这里记时长，避免与跨天拆分重复计算）
    _repo.saveFasting(
      state: 2,
      planHours: _targetHours.toInt(),
    );
    // 按自然日拆分归属：22:00→次日14:00 会记成前一天 2h + 当天 14h
    if (startedAt != null) {
      _repo.addFastingSession(
        startedAt,
        endedAt,
        planHours: _targetHours.toInt(),
      );
    }
    _loadWeek();
    WidgetSync.updateFasting(
      state: 2,
      planHours: _targetHours.toInt(),
    );
    _toast('本次断食已完成：${hours.toStringAsFixed(1)} 小时，已记入本周记录');
  }

  void _giveUp() {
    setState(() {
      _running = false;
      _startAt = null;
      _elapsed = Duration.zero;
    });
    WidgetSync.updateFasting(
      state: 0,
      planHours: _targetHours.toInt(),
    );
    _toast('已放弃本次断食，本次时长不计入记录');
  }

  Future<void> _reset() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('重置断食', style: AppTextStyle.titleMedium),
        content: Text('重置后，您过往的断食记录将被彻底清空，数据无法恢复，造成的风险和损失由您个人承担。',
            style: AppTextStyle.bodyMedium
                .copyWith(color: AppColors.textSecondary, height: 1.6)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('取消',
                style: AppTextStyle.label
                    .copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('确认重置',
                style: AppTextStyle.label.copyWith(
                    color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _running = false;
      _startAt = null;
      _elapsed = Duration.zero;
    });
    await _repo.clearFastingWeek();
    _loadWeek();
    if (!mounted) return;
    _toast('断食记录已清空');
  }

  Widget _header(AppLocalizations l) {
    return Row(children: <Widget>[
      Text(l.fasting, style: AppTextStyle.titleLarge),
      const SizedBox(width: 8),
      PillTag(text: '$_plan 轻断食', color: AppColors.primary),
      const Spacer(),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _historyToast,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.divider)),
          child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            const Icon(Icons.history_rounded,
                size: 15, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text('历史', style: AppTextStyle.caption.copyWith(fontSize: 12)),
          ]),
        ),
      ),
    ]);
  }

  Widget _ringCard(AppLocalizations l) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(children: <Widget>[
        SizedBox(
          width: 216,
          height: 216,
          child: CustomPaint(
            painter:
                _FastingRingPainter(progress: _progress, running: _running),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Icon(Icons.timelapse_rounded,
                      size: 13,
                      color: _running ? AppColors.primary : AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(_running ? l.fastingElapsed : '准备中',
                      style: AppTextStyle.caption),
                ]),
                const SizedBox(height: 2),
                Text(_clock,
                    style: AppTextStyle.numberBig.copyWith(
                        fontSize: 30,
                        color: _running
                            ? AppColors.textPrimary
                            : AppColors.textDisabled)),
                const SizedBox(height: 2),
                Text('目标 $_plan',
                    style: AppTextStyle.bodySmall.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(_running ? _remain : '点击下方按钮开始断食',
                    style: AppTextStyle.caption.copyWith(fontSize: 10)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          PillTag(
            text: _goalReached ? '已达成目标' : '完成度 ${(_progress * 100).round()}%',
            color: AppColors.primaryDeep,
            filled: _goalReached,
          ),
          if (_goalReached) ...<Widget>[
            const SizedBox(width: 6),
            Image.asset('assets/images/3.0x/jk_fasting_gou.png',
                width: 16, height: 16),
          ],
        ]),
      ]),
    );
  }

  Widget _actions(AppLocalizations l) {
    if (!_running) return GreenButton(text: l.fastingStart, onTap: _start);
    return Row(children: <Widget>[
      Expanded(flex: 3, child: GreenButton(text: l.fastingEnd, onTap: _finish)),
      const SizedBox(width: 10),
      Expanded(
        flex: 2,
        child: GestureDetector(
          onTap: _giveUp,
          child: Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: AppColors.dividerDark)),
            child: Text('放弃',
                style: AppTextStyle.button
                    .copyWith(color: AppColors.textSecondary)),
          ),
        ),
      ),
    ]);
  }

  Widget _planChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _plans.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final bool active = _plans[i] == _plan;
          return GestureDetector(
            onTap: () {
              setState(() => _plan = _plans[i]);
              // 正在断食时切换计划，同步落盘新的目标时长
              if (_running && _startAt != null) {
                _repo.saveFasting(
                  state: 1,
                  startAt: _startAt,
                  planHours: _targetHours.toInt(),
                );
              }
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                      color: active ? AppColors.primary : AppColors.divider)),
              child: Text(_plans[i],
                  style: AppTextStyle.label.copyWith(
                      color: active ? Colors.white : AppColors.textSecondary,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
            ),
          );
        },
      ),
    );
  }

  Widget _recordCard(AppLocalizations l) {
    final List<double> hours = _weekHours;
    final List<int> plans = _repo.fastingWeekPlans();
    final double total = hours.fold<double>(0, (double a, double b) => a + b);
    // 达标按"当天自己用的计划"判定，而不是当前选中的计划
    final int done = List<int>.generate(7, (int i) {
      final double h = hours.length > i ? hours[i] : 0;
      final int p =
          plans.length > i && plans[i] > 0 ? plans[i] : _targetHours.toInt();
      return (h > 0 && h >= p) ? 1 : 0;
    }).fold<int>(0, (int a, int b) => a + b);
    final int recorded = hours.where((double h) => h > 0).length;
    final double avg = recorded == 0 ? 0 : total / recorded;

    return AppCard(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SectionTitle(
                title: l.fastingRecord,
                icon: Icons.calendar_month,
                action: '本周 $done/$recorded',
                onAction: _openHistory),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: _openHistory,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: <Widget>[
                  Text('查看全部记录',
                      style: AppTextStyle.caption.copyWith(
                          fontSize: 10.5, color: AppColors.primary)),
                  const Icon(Icons.chevron_right,
                      size: 13, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
                children: List<Widget>.generate(7, (int i) {
              final double h = hours.length > i ? hours[i] : 0;
              final int target = plans.length > i && plans[i] > 0
                  ? plans[i]
                  : _targetHours.toInt();
              final bool on = target > 0 && h >= target;
              final bool partial = h > 0 && !on;
              final bool today = i == DateTime.now().weekday - 1;
              return Expanded(
                child: Column(children: <Widget>[
                  Container(
                    height: 34,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on
                          ? AppColors.primary
                          : (partial
                              ? AppColors.primaryLight
                              : AppColors.divider),
                      borderRadius: BorderRadius.circular(8),
                      border: today
                          ? Border.all(
                              color: on
                                  ? AppColors.primaryDeep
                                  : AppColors.primary,
                              width: 1.2)
                          : null,
                    ),
                    child: h > 0
                        ? Text(
                            h.toStringAsFixed(h % 1 == 0 ? 0 : 1),
                            style: AppTextStyle.caption.copyWith(
                              fontSize: 10.5,
                              color: on ? Colors.white : AppColors.primaryDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(_week[i],
                      style: AppTextStyle.caption.copyWith(
                          color: today ? AppColors.primary : AppColors.textHint,
                          fontWeight:
                              today ? FontWeight.w700 : FontWeight.w400)),
                ]),
              );
            })),
            const SizedBox(height: 12),
            Row(children: <Widget>[
              Image.asset('assets/images/3.0x/jk_fasting_gou.png',
                  width: 14,
                  height: 14,
                  errorBuilder: (_, __, ___) => const Icon(Icons.check_circle,
                      size: 14, color: AppColors.primary)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  recorded == 0
                      ? '本周还没有断食记录'
                      : '本周已完成 $done 次达标 · 平均 ${avg.toStringAsFixed(1)} 小时',
                  style: AppTextStyle.caption,
                ),
              ),
            ]),
          ]),
    );
  }

  Widget _scienceCard() {
    return AppCard(
      color: AppColors.primaryWash,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              const Icon(Icons.lightbulb_outline,
                  size: 16, color: AppColors.primaryDeep),
              const SizedBox(width: 5),
              Text('什么是 16:8 断食', style: AppTextStyle.titleSmall),
              const Spacer(),
              const PillTag(text: '轻断食', color: AppColors.primaryDeep),
            ]),
            const SizedBox(height: 8),
            Text(
                '16:8 断食指把每天进食集中在 8 小时窗口内（例如 12:00—20:00），其余 16 小时只喝水、'
                '黑咖啡或无糖茶，进食窗口内正常吃，不必刻意节食。',
                style: AppTextStyle.bodySmall
                    .copyWith(color: AppColors.textSecondary, height: 1.6)),
            const SizedBox(height: 6),
            Text(
                '长时间空腹会让胰岛素水平回落，身体更倾向动用脂肪供能，也有助于稳定餐后血糖。'
                '刚开始建议先从 12:12 过渡，出现头晕、心慌、出冷汗时请立即结束断食。',
                style: AppTextStyle.bodySmall
                    .copyWith(color: AppColors.textSecondary, height: 1.6)),
          ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          _header(l),
          const SizedBox(height: 10),
          _ringCard(l),
          const SizedBox(height: 14),
          _actions(l),
          const SizedBox(height: 18),
          SectionTitle(title: l.fastingPlan, icon: Icons.schedule),
          const SizedBox(height: 10),
          _planChips(),
          const SizedBox(height: 18),
          _recordCard(l),
          const SizedBox(height: 14),
          _scienceCard(),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded,
                  size: 16, color: AppColors.error),
              label: Text(l.fastingReset,
                  style: AppTextStyle.label.copyWith(color: AppColors.error)),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// 断食进度环：底色轨道 `primaryWash`，进度从 12 点方向顺时针填充。
class _FastingRingPainter extends CustomPainter {
  _FastingRingPainter({required this.progress, required this.running});

  final double progress;
  final bool running;

  static const double _stroke = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - _stroke) / 2,
    );

    canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..color = AppColors.primaryWash);

    if (progress <= 0) return;

    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: running
            ? const <Color>[
                AppColors.primaryLight,
                AppColors.primary,
                AppColors.primaryDeep
              ]
            : const <Color>[AppColors.primaryPale, AppColors.primary],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _FastingRingPainter old) =>
      old.progress != progress || old.running != running;
}
