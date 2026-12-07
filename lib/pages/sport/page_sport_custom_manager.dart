import 'package:flutter/material.dart';

import '../../bean/sport.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';
import 'page_custom_sport_edit.dart';

/// 自定义运动管理 —— 对应原工程 `pages/sport/page_sport_custom_manager.dart`
class SportCustomManagerPage extends StatefulWidget {
  const SportCustomManagerPage({super.key});

  @override
  State<SportCustomManagerPage> createState() => _SportCustomManagerPageState();
}

class _SportCustomManagerPageState extends State<SportCustomManagerPage> {
  List<Sport> _list = const <Sport>[];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _list = LocalRepository.I.customSports();
    if (mounted) setState(() {});
  }

  Future<void> _openEdit([Sport? s]) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => CustomSportEditPage(sport: s)),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('自定义运动'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openEdit(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _list.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: <Widget>[
                const EmptyView(
                  asset: 'assets/images/3.0x/sport_empty.png',
                  text: '还没有自定义运动',
                  height: 200,
                ),
                const SizedBox(height: 6),
                GreenButton(text: '新建运动', onTap: () => _openEdit()),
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
                          '内置 20 种常见运动已覆盖大部分场景；'
                          '常做的（爬山、跳绳双摇、特定器械）可以自己建一条，'
                          '填一个接近的 MET 值即可。',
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
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              itemCount: _list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext c, int i) {
                final Sport s = _list[i];
                return AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () => _openEdit(s),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(s.sportName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle.titleSmall),
                                ),
                                const SizedBox(width: 6),
                                PillTag(
                                  text: s.sportLabels.isEmpty
                                      ? '其他'
                                      : s.sportLabels,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'MET ${s.calorie.toStringAsFixed(1)} · '
                              '60kg 做 30 分钟 ≈ '
                              '${(s.calorie * 60 * 0.5).toStringAsFixed(0)} kcal',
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
                );
              },
            ),
    );
  }
}
