import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';

/// 热量环 — 对应原工程 `lib/widget/arc_view.dart` +
/// `widget/bounded_arc_progress_bar.dart` + `widget/animated_calorie_text.dart`。
///
/// 视觉：270° 起始于左下，顺时针填充；缺口在底部（仿原版热量表盘）。
class CalorieRing extends StatelessWidget {
  const CalorieRing({
    super.key,
    required this.consumed,
    required this.budget,
    this.burned = 0,
    this.size = 208,
    this.strokeWidth = 14,
    this.showCenterText = true,
    this.trackColor,
  });

  final double consumed;
  final double budget;
  final double burned;
  final double size;
  final double strokeWidth;
  final bool showCenterText;

  /// 轨道色；为空时按亮/暗主题自动选择
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final double progress =
        budget <= 0 ? 0 : (consumed / budget).clamp(0.0, 1.0);
    final double remaining = budget + burned - consumed;
    final bool over = remaining < 0;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // 深色下 primaryWash 过亮，改用低透明度主色作为轨道
    final Color track = trackColor ??
        (isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.primaryWash);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: value,
              strokeWidth: strokeWidth,
              over: over,
              trackColor: track,
            ),
            child: showCenterText
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          over ? '超出' : '还可摄入',
                          style: AppTextStyle.caption,
                        ),
                        const SizedBox(height: 2),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: remaining.abs().toStringAsFixed(0),
                                style: AppTextStyle.numberHuge.copyWith(
                                  color: over
                                      ? AppColors.error
                                      : AppColors.textPrimary,
                                  fontSize: size * 0.24,
                                ),
                              ),
                              TextSpan(
                                text: ' kcal',
                                style: AppTextStyle.unit.copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '预算 ${budget.toStringAsFixed(0)} · 已摄入 ${consumed.toStringAsFixed(0)}',
                          style: AppTextStyle.caption.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.over,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final bool over;
  final Color trackColor;

  static const double _startAngle = math.pi * 0.75; // 135°
  static const double _sweepTotal = math.pi * 1.5; // 270°

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - strokeWidth) / 2,
    );

    // 轨道
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, _startAngle, _sweepTotal, false, track);

    if (progress <= 0) return;

    // 进度
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: _startAngle,
        endAngle: _startAngle + _sweepTotal,
        colors: over
            ? <Color>[AppColors.fat, AppColors.error]
            : <Color>[
                AppColors.primaryLight,
                AppColors.primary,
                AppColors.primaryDeep
              ],
        transform: GradientRotation(_startAngle),
      ).createShader(rect);

    canvas.drawArc(rect, _startAngle, _sweepTotal * progress, false, arc);

    // 末端圆点
    final double end = _startAngle + _sweepTotal * progress;
    final Offset dot = Offset(
      rect.center.dx + rect.width / 2 * math.cos(end),
      rect.center.dy + rect.width / 2 * math.sin(end),
    );
    canvas.drawCircle(
      dot,
      strokeWidth * 0.42,
      Paint()..color = over ? AppColors.error : AppColors.primaryDeep,
    );
    canvas.drawCircle(
      dot,
      strokeWidth * 0.24,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.over != over ||
      old.trackColor != trackColor;
}

/// 小型营养环（碳水/蛋白/脂肪三项浮层展示）
class MacroRing extends StatelessWidget {
  const MacroRing({
    super.key,
    required this.value,
    required this.color,
    required this.label,
    required this.amount,
    required this.plan,
    this.size = 62,
  });

  final double value;
  final Color color;
  final String label;
  final double amount;
  final double plan;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, double v, __) => SizedBox(
                  width: size,
                  height: size,
                  child: CircularProgressIndicator(
                    value: v,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: color.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    amount.toStringAsFixed(0),
                    style: AppTextStyle.numberSmall.copyWith(
                      fontSize: size * 0.26,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'g',
                    style: AppTextStyle.caption.copyWith(fontSize: 8),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyle.caption),
      ],
    );
  }
}

/// 横向营养条（膳食纤维 / 钠 等次要素）
class NutritionBar extends StatelessWidget {
  const NutritionBar({
    super.key,
    required this.label,
    required this.value,
    required this.plan,
    required this.color,
    this.unit = 'g',
  });

  final String label;
  final double value;
  final double plan;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final double p = plan <= 0 ? 0 : (value / plan).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(label, style: AppTextStyle.caption),
            const Spacer(),
            Text(
              '${value.toStringAsFixed(value >= 100 ? 0 : 1)} / ${plan.toStringAsFixed(0)}$unit',
              style: AppTextStyle.caption,
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: p,
            minHeight: 4,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
