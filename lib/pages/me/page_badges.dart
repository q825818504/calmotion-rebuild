import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';

/// 徽章 / 成就 —— 对应原工程 `pages/hot/report/BadgeDialog.dart`
///
/// 全部基于本机数据实时判定，不依赖服务端。
class BadgePage extends StatefulWidget {
  const BadgePage({super.key});

  @override
  State<BadgePage> createState() => _BadgePageState();
}

class _BadgePageState extends State<BadgePage> {
  late List<_Badge> _badges;

  @override
  void initState() {
    super.initState();
    _badges = _compute();
  }

  List<_Badge> _compute() {
    final repo = LocalRepository.I;
    final int days = repo.recordedDates().length;
    final int streak = repo.streakDays();
    final List<dynamic> body = repo.bodyRecords();
    final List<dynamic> fasting = repo.fastingHistory();
    final int fastDone = fasting
        .where((dynamic e) => e.achieved(16))
        .length;
    final int recipes = repo.recipes().length;
    final int notes = repo.notesCount();
    final int customFoods = repo.customFoods().length;

    return <_Badge>[
      _Badge('第一步', '完成第一次饮食记录', days >= 1, days, 1),
      _Badge('坚持三天', '连续记录 3 天', streak >= 3, streak, 3),
      _Badge('一周不断', '连续记录 7 天', streak >= 7, streak, 7),
      _Badge('月度铁人', '连续记录 30 天', streak >= 30, streak, 30),
      _Badge('记录 30 天', '累计 30 天有记录', days >= 30, days, 30),
      _Badge('记录 100 天', '累计 100 天有记录', days >= 100, days, 100),
      _Badge('第一次断食', '完成一次断食', fasting.isNotEmpty,
          fasting.length, 1),
      _Badge('断食达人', '达标断食 7 次', fastDone >= 7, fastDone, 7),
      _Badge('体重打卡', '记录一次体重', body.isNotEmpty, body.length, 1),
      _Badge('体重观察者', '记录 20 次体重', body.length >= 20, body.length, 20),
      _Badge('食谱收藏家', '创建 3 份食谱', recipes >= 3, recipes, 3),
      _Badge('日记作者', '写 5 篇日记', notes >= 5, notes, 5),
      _Badge('自定义先锋', '新建 3 条自定义食物', customFoods >= 3,
          customFoods, 3),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final int unlocked = _badges.where((_Badge b) => b.unlocked).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('徽章'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryWash,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/3.0x/trophy.png',
                    width: 28,
                    height: 28,
                    errorBuilder: (_, __, ___) => const Icon(Icons.emoji_events,
                        size: 26, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('已解锁 $unlocked / ${_badges.length}',
                          style:
                              AppTextStyle.titleSmall.copyWith(fontSize: 14)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _badges.isEmpty
                              ? 0
                              : unlocked / _badges.length,
                          minHeight: 6,
                          backgroundColor: AppColors.primaryWash,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle(title: '全部成就', action: '${_badges.length} 项'),
          const SizedBox(height: 8),
          for (final _Badge b in _badges)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: b.unlocked
                            ? AppColors.primaryWash
                            : const Color(0xFFF1F3F2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        b.unlocked ? Icons.emoji_events : Icons.lock_outline,
                        size: 18,
                        color: b.unlocked
                            ? AppColors.primary
                            : AppColors.textHint,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            b.name,
                            style: AppTextStyle.bodyMedium.copyWith(
                              fontSize: 12.5,
                              color: b.unlocked
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                              fontWeight:
                                  b.unlocked ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(b.desc,
                              style: AppTextStyle.caption.copyWith(fontSize: 10)),
                        ],
                      ),
                    ),
                    if (!b.unlocked)
                      Text(
                        '${b.current}/${b.target}',
                        style: AppTextStyle.caption.copyWith(
                          fontSize: 10.5,
                          color: AppColors.textHint,
                        ),
                      )
                    else
                      const PillTag(text: '已解锁', color: AppColors.primary),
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
                    '徽章全部按本机数据实时计算，不需要联网，也不会丢。'
                    '删除记录后对应徽章可能变回未解锁。',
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
      ),
    );
  }
}

class _Badge {
  const _Badge(this.name, this.desc, this.unlocked, this.current, this.target);

  final String name;
  final String desc;
  final bool unlocked;
  final int current;
  final int target;
}
