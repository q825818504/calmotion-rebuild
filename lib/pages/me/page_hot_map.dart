import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 年视图热力图 —— 对应原工程 `pages/me/statistic/hot_map.dart`
///
/// 365 天网格（53 周 × 7 行），颜色深浅按当天摄入热量相对预算的比例分级。
/// 完全没有记录的日子留空，不参与分级。
class HotMapPage extends StatefulWidget {
  const HotMapPage({super.key});

  @override
  State<HotMapPage> createState() => _HotMapPageState();
}

class _HotMapPageState extends State<HotMapPage> {
  static const int _days = 365;
  late List<double> _values;
  late double _budget;
  int _sel = -1;

  @override
  void initState() {
    super.initState();
    _values = LocalRepository.I.dailyCalories(days: _days);
    // 缓存预算：单元格渲染 365 次，不能每次都同步读 SharedPreferences
    _budget = LocalRepository.I.loadProfile().caloriePlan;
  }

  /// 0 = 无记录；1~5 = 强度
  int _level(int i, double budget) {
    if (i < 0 || i >= _values.length) return 0;
    final double v = _values[i];
    if (v <= 0) return 0;
    if (budget <= 0) return 1;
    final double r = v / budget;
    if (r < 0.5) return 1;
    if (r < 0.8) return 2;
    if (r <= 1.05) return 3;
    if (r < 1.3) return 4;
    return 5;
  }

  Color _color(int level) {
    switch (level) {
      case 0:
        return const Color(0xFFF1F3F2);
      case 1:
        return const Color(0xFFD8F0DD);
      case 2:
        return const Color(0xFFA8DEB4);
      case 3:
        return const Color(0xFF7ACD8D);
      case 4:
        return AppColors.primary;
      default:
        return AppColors.fat;
    }
  }

  DateTime get _start {
    final DateTime now = DateTime.now();
    final DateTime d = now.subtract(const Duration(days: _days - 1));
    return DateTime(d.year, d.month, d.day);
  }

  @override
  Widget build(BuildContext context) {
    final double budget = _budget;
    final DateTime start = _start;
    // 让第一列从周一开始
    final int lead = (start.weekday - 1) % 7;
    final int total = lead + _days;
    final int weeks = (total / 7).ceil();

    final int active =
        _values.where((double v) => v > 0).length;
    final int over = _values
        .where((double v) => v > 0 && v > budget * 1.05)
        .length;
    final double monthAvg = active == 0
        ? 0
        : _values.where((double v) => v > 0).reduce((a, b) => a + b) / active;

    final List<String> monthLabels = <String>[];
    int lastMonth = -1;
    for (int w = 0; w < weeks; w++) {
      final int idx = w * 7 - lead;
      final DateTime d = start.add(Duration(days: idx));
      if (d.year == start.year && d.month != lastMonth) {
        lastMonth = d.month;
        monthLabels.add('${d.month}月');
      } else {
        monthLabels.add('');
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('记录热力图'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                _stat('有记录', '$active', '天'),
                _div(),
                _stat('超标', '$over', '天'),
                _div(),
                _stat('日均', monthAvg.toStringAsFixed(0), 'kcal'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          SectionTitle(title: '近一年', action: '$active / $_days 天'),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // 月份标签
                Row(
                  children: <Widget>[
                    const SizedBox(width: 16),
                    for (final String m in monthLabels)
                      SizedBox(
                        width: 12,
                        child: m.isEmpty
                            ? const SizedBox.shrink()
                            : Transform.rotate(
                                angle: -0.9,
                                child: Text(
                                  m,
                                  style: AppTextStyle.caption
                                      .copyWith(fontSize: 7.5),
                                ),
                              ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // 星期标签
                    SizedBox(
                      width: 16,
                      child: Column(
                        children: <Widget>[
                          for (int r = 0; r < 7; r++)
                            SizedBox(
                              height: 12,
                              child: Text(
                                r == 0 ? '一' : (r == 3 ? '四' : (r == 6 ? '日' : '')),
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 7.5),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // 网格
                    Expanded(
                      child: GestureDetector(
                        onTapDown: (TapDownDetails d) {
                          final double cellW =
                              (MediaQuery.of(context).size.width - 28 - 16 - 10) /
                                  weeks;
                          final int col = (d.localPosition.dx / cellW).floor();
                          final int row = (d.localPosition.dy / 12).floor();
                          final int i = col * 7 + row - lead;
                          if (i >= 0 && i < _days) {
                            setState(() => _sel = i);
                          }
                        },
                        child: Row(
                          children: <Widget>[
                            for (int w = 0; w < weeks; w++)
                              Column(
                                children: <Widget>[
                                  for (int r = 0; r < 7; r++)
                                    _cell(w * 7 + r - lead),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // 图例
                Row(
                  children: <Widget>[
                    Text('少',
                        style: AppTextStyle.caption.copyWith(fontSize: 8)),
                    const SizedBox(width: 4),
                    for (int i = 0; i <= 5; i++) ...<Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: _color(i),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                    const SizedBox(width: 4),
                    Text('多',
                        style: AppTextStyle.caption.copyWith(fontSize: 8)),
                  ],
                ),
              ],
            ),
          ),
          if (_sel >= 0) ...<Widget>[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: <Widget>[
                  Text(_dateOf(_sel),
                      style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
                  const SizedBox(width: 8),
                  PillTag(
                    text: _values[_sel] <= 0
                        ? '无记录'
                        : '${_values[_sel].toStringAsFixed(0)} kcal',
                    color: _values[_sel] <= 0
                        ? AppColors.textSecondary
                        : AppColors.primary,
                  ),
                  const Spacer(),
                  Text(
                    '预算 ${budget.toStringAsFixed(0)}',
                    style: AppTextStyle.caption.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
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
                    '颜色按当天摄入热量占预算的比例分级：'
                    '浅绿（<50%）→ 绿（50~80%）→ 深绿（达标）→ 最深（略超）→ 橙红（超 30% 以上）。\n'
                    '空白格 = 那天没有饮食记录。点任意格子查看当天数值。',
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

  Widget _cell(int i) {
    final int lv = (i < 0 || i >= _days) ? -1 : _level(i, _budget);
    final bool on = i == _sel;
    return GestureDetector(
      onTap: () {
        if (i >= 0 && i < _days) setState(() => _sel = i);
      },
      child: Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: lv < 0 ? Colors.transparent : _color(lv),
          borderRadius: BorderRadius.circular(2),
          border: on
              ? Border.all(color: AppColors.textPrimary, width: 1.2)
              : null,
        ),
      ),
    );
  }

  String _dateOf(int i) {
    final DateTime d = _start.add(Duration(days: i));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Widget _stat(String label, String value, String unit) => Expanded(
        child: Column(
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(value,
                    style: AppTextStyle.titleMedium.copyWith(
                      fontSize: 15,
                      color: AppColors.primaryDeep,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(width: 2),
                Text(unit,
                    style: AppTextStyle.caption.copyWith(fontSize: 8.5)),
              ],
            ),
            const SizedBox(height: 2),
            Text(label,
                style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
          ],
        ),
      );

  Widget _div() => Container(width: 1, height: 22, color: AppColors.divider);
}
