import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_store.dart';
import '../../local/local_repository.dart';
import '../../widget/app_card.dart';
import '../../update/update_checker.dart';
import '../../update/update_dialog.dart';

/// 关于 / 帮助 / 更多 —— 对应原工程
/// `pages/me/page_about.dart`、`page_help.dart`、`page_more.dart`
///
/// 合并成一个页面，用三个分段展示，避免为静态内容建三个文件。
class AboutPage extends StatefulWidget {
  const AboutPage({super.key, this.initialTab = 0});

  /// 0 关于 / 1 帮助 / 2 更多
  final int initialTab;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  late int _tab = widget.initialTab;

  static const List<String> _tabs = <String>['关于', '帮助', '更多'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_tabs[_tab]),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Column(
        children: <Widget>[
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = i),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tab == i
                              ? AppColors.primary
                              : AppColors.primaryWash,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _tabs[i],
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _tab == i
                                ? Colors.white
                                : AppColors.primaryDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
              children: <Widget>[
                if (_tab == 0) ..._about(),
                if (_tab == 1) ..._help(),
                if (_tab == 2) ..._more(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 关于 ──
  List<Widget> _about() => <Widget>[
        Center(
          child: Column(
            children: <Widget>[
              Image.asset(
                'assets/images/3.0x/fitness_logo_round.png',
                width: 72,
                height: 72,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.eco,
                  size: 60,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text('食卡卡', style: AppTextStyle.titleMedium.copyWith(fontSize: 18)),
              const SizedBox(height: 3),
              Text('本地无限制版 v1.0.0',
                  style: AppTextStyle.caption.copyWith(fontSize: 10.5)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            children: <Widget>[
              _kv('包名', 'com.jk.fitness'),
              _kv('版本', '4.0.2 (294)'),
              _kv('架构', 'Flutter + 原生桌面小组件'),
              _kv('数据存放', '本机 SharedPreferences'),
              _kv('网络', '仅 AI 对话（可关闭）'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('这个版本做了什么', style: AppTextStyle.label),
              const SizedBox(height: 8),
              Text(
                '• 所有需要登录、会员、付费的功能已全部移除\n'
                '• 饮食 / 运动 / 饮水 / 断食 / 体重 / 食谱 / 日记全部离线可用\n'
                '• AI 助理可接入你自己的模型（OpenCode Go、Magpie 或任意 OpenAI 兼容端点）\n'
                '• 备份支持导出到文件或剪贴板，恢复可选覆盖或合并\n'
                '• 桌面小组件 7 个，支持深色跟随与点击直达',
                style: AppTextStyle.caption.copyWith(
                  fontSize: 11,
                  height: 1.75,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.warning_amber_outlined,
                  size: 15, color: AppColors.vipGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '本应用为学习用途的复刻工程，界面与文案参考原应用。'
                  '营养数据来自公开食物成分表，仅作估算参考，不构成医学或营养建议。'
                  '如有健康问题请咨询专业人士。',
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
      ];

  // ── 帮助 ──
  List<Widget> _help() => <Widget>[
        for (final (String, List<String>) item in _faq)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.$1,
                      style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
                  const SizedBox(height: 6),
                  for (final String line in item.$2)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        line,
                        style: AppTextStyle.caption.copyWith(
                          fontSize: 11,
                          height: 1.7,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ];

  static const List<(String, List<String>)> _faq = <(String, List<String>)>[
    ('怎么记一顿饭？', <String>[
      '首页对应餐次右侧的「+」→ 搜索或按分类挑食物 → 选份量 → 保存。',
      '长按已记录的条目可以改份量、改时间或删除。',
    ]),
    ('热量是怎么算的？', <String>[
      '食物库给的是「每 100g」营养值，记录时按你选的克数等比折算。',
      '每个食物有自己的「1 单位克重」，比如一碗米饭按 150g 算，选「1 碗」就等于 150g。',
    ]),
    ('AI 不回复 / 报错怎么办？', <String>[
      '先到「我的 → AI 供应商」点「测试连接」，会直接显示端点返回的错误。',
      '常见原因：API Key 失效、模型名写错、端点少了 /v1、网络需要代理。',
      '也可以完全不配置 —— 此时 AI 用本地规则回答，离线也能用。',
    ]),
    ('断食计时杀后台会丢吗？', <String>[
      '不会。开始断食时状态就写进了本机，重开 App 会按开始时间继续计时。',
      '注意：不要「强行停止」应用，那会清掉计时器的内存态（记录仍在）。',
    ]),
    ('数据怎么迁移到新手机？', <String>[
      '「我的 → 数据导出」→ 导出到文件或复制到剪贴板。',
      '新手机打开「数据导出」→ 选择「合并（保留本机）」——'
          '同一天取并集，本机已有档案不会被旧机覆盖。',
    ]),
    ('连续记录天数是怎么算的？', <String>[
      '按有饮食或运动记录的自然日连续计算，今天没记则从昨天往前数。',
      '删除某天全部记录后，那天不再计入。',
    ]),
  ];

  // ── 更多 ──
  List<Widget> _more() => <Widget>[
        AppCard(
          child: Column(
            children: <Widget>[
              _action('检查更新', '对比 GitHub Releases 上的最新版本', () {
                UpdateDialog.show(context);
              }),
              _action('更新源', UpdateChecker.repo(), () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (_) => const UpdateSourceSheet(),
                );
              }),
              _action('清除缓存图片', '删除日记里不再引用的配图', _cleanImages),
              _action('重置首次引导', '下次启动重新走一遍引导', _resetGuide),
              _action('导出诊断信息', '复制环境与数据规模，便于反馈问题', _diag),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('数据规模', style: AppTextStyle.label),
              const SizedBox(height: 8),
              Builder(builder: (BuildContext c) {
                final repo = LocalRepository.I;
                return Column(
                  children: <Widget>[
                    _kv('饮食/运动记录', '${repo.recordedDates().length} 天'),
                    _kv('体重记录', '${repo.bodyRecords().length} 条'),
                    _kv('食谱', '${repo.recipes().length} 份'),
                    _kv('自定义食物', '${repo.customFoods().length} 条'),
                    _kv('自定义运动', '${repo.customSports().length} 条'),
                    _kv('本地键总数', '${LocalStore.I.keys.length} 个'),
                  ],
                );
              }),
            ],
          ),
        ),
      ];

  Future<void> _cleanImages() async {
    _toast('配图在删除日记时会一并清理，这里暂不需要单独操作');
  }

  Future<void> _resetGuide() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('重置引导'),
        content: const Text('下次启动会重新显示首次使用引导，已有数据不受影响。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('重置'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalStore.I.writeMap('profile', <String, dynamic>{'guideDone': false});
    _toast('已重置，下次启动生效');
  }

  Future<void> _diag() async {
    final repo = LocalRepository.I;
    final String text = <String>[
      '食卡卡 本地版 诊断信息',
      '包名 com.jk.fitness / 4.0.2 (294)',
      '记录天数 ${repo.recordedDates().length}',
      '体重记录 ${repo.bodyRecords().length}',
      '食谱 ${repo.recipes().length}',
      '自定义食物 ${repo.customFoods().length}',
      '自定义运动 ${repo.customSports().length}',
      '本地键 ${LocalStore.I.keys.length}',
      '断食记录 ${repo.fastingHistory().length}',
    ].join('\n');
    await _copy(text);
    _toast('诊断信息已复制');
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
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

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(
                child: Text(k,
                    style: AppTextStyle.caption.copyWith(fontSize: 11))),
            Text(v,
                style: AppTextStyle.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.textPrimary,
                )),
          ],
        ),
      );

  Widget _action(String title, String sub, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title,
                        style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: AppTextStyle.caption.copyWith(fontSize: 10)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 16, color: AppColors.textHint),
            ],
          ),
        ),
      );
}
