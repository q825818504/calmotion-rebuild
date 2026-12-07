import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 断食记录 —— 对应原工程 `pages/abrosia/page_fasting_record.dart`
///
/// 数据来自 `local.fasting.<yyyy-MM-dd>`，按日期倒序列出。
/// 达标判定用「当天记录的计划」，没有记录计划的老数据回退到当前计划。
class FastingRecordPage extends StatefulWidget {
  const FastingRecordPage({super.key, this.fallbackPlan = 16});

  /// 当前选中的计划小时数，用于老数据（没有 plan 字段）的判定
  final int fallbackPlan;

  @override
  State<FastingRecordPage> createState() => _FastingRecordPageState();
}

class _FastingRecordPageState extends State<FastingRecordPage> {
  List<FastingHistoryEntry> _list = const <FastingHistoryEntry>[];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _list = LocalRepository.I.fastingHistory();
    if (mounted) setState(() {});
  }

  Future<void> _delete(FastingHistoryEntry e) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确认删除 ${e.date} 的断食记录（${e.hours.toStringAsFixed(1)} 小时）吗？'),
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
    await LocalRepository.I.removeFastingDay(e.date);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final int done = _list
        .where((FastingHistoryEntry e) => e.achieved(widget.fallbackPlan))
        .length;
    double total = 0;
    double maxH = 0;
    for (final FastingHistoryEntry e in _list) {
      total += e.hours;
      if (e.hours > maxH) maxH = e.hours;
    }
    final double avg = _list.isEmpty ? 0 : total / _list.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('断食记录'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          // ── 统计 ──
          AppCard(
            child: Row(
              children: <Widget>[
                _stat('总次数', '${_list.length}', '次'),
                _divider(),
                _stat('达标', '$done', '次'),
                _divider(),
                _stat('平均', avg.toStringAsFixed(1), 'h'),
                _divider(),
                _stat('最长', maxH.toStringAsFixed(1), 'h'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_list.isEmpty)
            const EmptyView(
              asset: 'assets/images/3.0x/fasting_empty.png',
              text: '还没有断食记录\n去断食页完成一次就会有记录',
              height: 240,
            )
          else ...<Widget>[
            SectionTitle(
              title: '全部记录',
              action: '${_list.length} 天',
            ),
            const SizedBox(height: 8),
            for (final FastingHistoryEntry e in _list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  onTap: () => _delete(e),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primaryWash,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              e.hours.toStringAsFixed(1),
                              style: AppTextStyle.titleSmall.copyWith(
                                fontSize: 13,
                                color: AppColors.primaryDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text('小时',
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 8.5)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(e.monthDay,
                                    style: AppTextStyle.bodyMedium
                                        .copyWith(fontSize: 12.5)),
                                const SizedBox(width: 6),
                                if (e.achieved(widget.fallbackPlan))
                                  const PillTag(
                                      text: '达标', color: AppColors.primary)
                                else
                                  PillTag(
                                    text: '未达标',
                                    color: AppColors.textSecondary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '目标 ${e.plan > 0 ? e.plan : widget.fallbackPlan}h'
                              '${e.hours > (e.plan > 0 ? e.plan : widget.fallbackPlan) ? ' · 超出 ${(e.hours - (e.plan > 0 ? e.plan : widget.fallbackPlan)).toStringAsFixed(1)}h' : ''}',
                              style:
                                  AppTextStyle.caption.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          size: 16, color: AppColors.textHint),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.info_outline,
                      size: 15, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '每条记录记在「断食结束的那一天」；'
                      '跨天断食（如 22:00→次日14:00）会按自然日拆分，'
                      '前一天 2 小时、当天 14 小时。\n'
                      '达标判定用当天实际使用的计划，之后切换计划不会改写历史。',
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
      ),
    );
  }

  Widget _stat(String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(value,
                  style: AppTextStyle.titleMedium.copyWith(
                    fontSize: 16,
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(width: 2),
              Text(unit,
                  style: AppTextStyle.caption.copyWith(fontSize: 9)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 26,
        color: AppColors.divider,
      );
}
