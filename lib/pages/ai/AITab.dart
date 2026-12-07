import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../bean/Profile.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';
import '../aiAgent/models/ai_models.dart';
import '../aiAgent/widgets/ai_part_registry.dart';
import '../../ai/ai_client.dart';
import '../../ai/ai_provider.dart';
import '../../bean/Diary.dart';
import '../../bean/body_data.dart';
import '../me/page_ai_provider.dart';
import '../../ai/ai_session.dart';
import '../food/page_ai_food_photo.dart';

/// AI 健康助理 —— 底部第 3 个 tab。
///
/// 本地无限制版特点：
/// - **无限次对话**（原应用按「AI 电量」计费，此处已移除）
/// - 回复由本地规则生成，掺入真实本地数据（今日热量/蛋白质/断食时长）
/// - 回复按 **分区** 渲染（`thought` / `text` / `card`），
///   对应原工程 `pages/aiAgent/widgets/ai_part_registry.dart`
class AiTabPage extends StatefulWidget {
  const AiTabPage({super.key});

  @override
  State<AiTabPage> createState() => _AiTabPageState();
}

class _AiTabPageState extends State<AiTabPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  final List<AiMessage> _msgs = <AiMessage>[];
  int _seq = 0;
  Timer? _timer;

  static const List<String> _suggestions = <String>[
    '帮我分析今天的饮食',
    '我这周热量超标了吗',
    '推荐一份高蛋白早餐',
    '断食期间可以喝什么',
  ];

  @override
  void initState() {
    super.initState();
    _provider = AiProvider.load();
    _boot();
  }

  Future<void> _boot() async {
    await AiSession.migrateLegacy();
    _restore();
    await _reloadSessions();
  }

  Future<void> _reloadSessions() async {
    if (!mounted) return;
    setState(() => _sessions = AiSession.all());
  }

  /// 当前 AI 供应商（`local.ai.provider`）
  AiProvider _provider = AiProvider.empty;

  /// 当前会话 id
  String _sid = '';

  /// 会话列表（按 updatedAt 倒序）
  List<AiSession> _sessions = const <AiSession>[];

  Future<void> _openProviderPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AiProviderPage()),
    );
    if (!mounted) return;
    setState(() => _provider = AiProvider.load());
  }

  /// 欢迎语
  AiMessage _welcome() => AiMessage(
        id: _seq++,
        fromUser: false,
        parts: const <AiPart>[
          AiTextPart(
            '你好，我是食卡卡 AI 健康助理。\n'
            '本机所有功能不限制次数，我可以帮你复盘饮食、估算热量、规划断食窗口。\n'
            '你可以直接问我，也可以点下面的快捷提问。\n\n'
            '⚠️ 当前未配置 AI 供应商，回答由本机规则生成。'
            '点右上角的调参图标可接入真实模型。',
          ),
        ],
      );

  /// 会话内容没变，只是外部数据变了（如拍照识食后）——保持消息不变，
  /// 仅刷新页面状态
  void _restoreFromCurrentSession() {
    setState(() {});
  }

  /// 从当前会话恢复
  void _restore() {
    _msgs.clear();
    final AiSession? s = AiSession.current();
    if (s == null) {
      _sid = '';
      _msgs.add(_welcome());
      return;
    }
    _sid = s.id;
    final List<AiMessage> list = <AiMessage>[];
    for (final Map<String, dynamic> e in s.messages) {
      final AiMessage? m = aiMessageFromJson(e);
      if (m != null) list.add(m);
    }
    if (list.isEmpty) {
      _msgs.add(_welcome());
      return;
    }
    int maxId = 0;
    for (final AiMessage m in list) {
      if (m.id > maxId) maxId = m.id;
    }
    _seq = maxId + 1;
    _msgs.addAll(list);
  }

  /// 落盘到当前会话（跳过 pending）
  void _persist() {
    final List<Map<String, dynamic>> data = _msgs
        .where((AiMessage m) => !m.pending)
        .map((AiMessage m) => m.toJson())
        .toList();
    final int now = DateTime.now().millisecondsSinceEpoch;
    if (_sid.isEmpty) {
      // 还没有会话 -> 立即建一个，避免首条消息丢失
      AiSession.create(title: AiSession.titleFrom(data)).then((AiSession s) {
        _sid = s.id;
        AiSession.save(s.copyWith(messages: data, updatedAt: now));
      });
      return;
    }
    AiSession? cur;
    for (final AiSession s in AiSession.all()) {
      if (s.id == _sid) {
        cur = s;
        break;
      }
    }
    final AiSession next = (cur ?? AiSession(id: _sid, createdAt: now))
        .copyWith(title: AiSession.titleFrom(data), messages: data, updatedAt: now);
    AiSession.save(next);
    _reloadSessions();
  }

  Future<void> _copyMessage(AiMessage m) async {
    final String t = m.plainText.trim();
    if (t.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: t));
    if (mounted) _toast('已复制到剪贴板');
  }

  /// 会话列表弹窗
  Future<void> _openSessionList() async {
    await _reloadSessions();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => StatefulBuilder(
        builder: (BuildContext c, StateSetter setSheet) {
          final List<AiSession> list = AiSession.all();
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(c).size.height * 0.62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 10, 8),
                    child: Row(
                      children: <Widget>[
                        Text('会话', style: AppTextStyle.titleMedium),
                        const SizedBox(width: 6),
                        Text('${list.length} 个',
                            style: AppTextStyle.caption.copyWith(fontSize: 10)),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () async {
                            await AiSession.create();
                            await _reloadSessions();
                            if (!mounted) return;
                            setSheet(() {});
                            Navigator.of(c).pop();
                            _restore();
                            setState(() {});
                            _toast('已新建会话');
                          },
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('新建'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: list.isEmpty
                        ? const Center(
                            child: EmptyView(text: '还没有会话', height: 160))
                        : ListView.separated(
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (BuildContext c, int i) {
                              final AiSession s = list[i];
                              final bool on = s.id == _sid;
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  on
                                      ? Icons.chat_bubble
                                      : Icons.chat_bubble_outline,
                                  size: 18,
                                  color: on
                                      ? AppColors.primary
                                      : AppColors.textHint,
                                ),
                                title: Text(
                                  s.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.bodyMedium.copyWith(
                                    fontSize: 13,
                                    fontWeight:
                                        on ? FontWeight.w600 : FontWeight.w400,
                                    color: on
                                        ? AppColors.primaryDeep
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  '${s.count} 条 · ${_fmtTime(s.updatedAt)}',
                                  style: AppTextStyle.caption
                                      .copyWith(fontSize: 10),
                                ),
                                trailing: PopupMenuButton<String>(
                                  iconSize: 16,
                                  icon: const Icon(Icons.more_horiz,
                                      color: AppColors.textHint),
                                  onSelected: (String v) async {
                                    Navigator.of(c).pop();
                                    if (v == 'rename') {
                                      await _renameSession(s);
                                    } else if (v == 'delete') {
                                      await _deleteSession(s);
                                    }
                                  },
                                  itemBuilder: (_) =>
                                      const <PopupMenuEntry<String>>[
                                    PopupMenuItem<String>(
                                        value: 'rename', child: Text('重命名')),
                                    PopupMenuItem<String>(
                                        value: 'delete', child: Text('删除')),
                                  ],
                                ),
                                onTap: () async {
                                  await AiSession.setCurrent(s.id);
                                  Navigator.of(c).pop();
                                  _restore();
                                  _reloadSessions();
                                  if (mounted) setState(() {});
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    await _reloadSessions();
  }

  String _fmtTime(int ms) {
    if (ms <= 0) return '—';
    final DateTime t = DateTime.fromMillisecondsSinceEpoch(ms);
    final DateTime now = DateTime.now();
    final String hhmm = '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
    if (t.year == now.year && t.month == now.month && t.day == now.day) {
      return hhmm;
    }
    return '${t.month.toString().padLeft(2, '0')}-'
        '${t.day.toString().padLeft(2, '0')} $hhmm';
  }

  Future<void> _renameSession(AiSession s) async {
    final TextEditingController c2 = TextEditingController(text: s.title);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('重命名会话'),
        content: TextField(
          controller: c2,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入标题'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final String t = c2.text.trim();
    if (t.isEmpty) return;
    await AiSession.save(s.copyWith(
      title: t,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
    await _reloadSessions();
    if (mounted) setState(() {});
  }

  Future<void> _deleteSession(AiSession s) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除会话'),
        content: Text('确认删除「${s.title}」吗？共 ${s.count} 条消息，无法恢复。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('删除',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AiSession.remove(s.id);
    await _reloadSessions();
    if (!mounted) return;
    if (_sid == s.id) {
      _restore();
      setState(() {});
    } else {
      setState(() {});
    }
  }

  Future<void> _clearHistory() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('清空对话'),
        content: const Text('本机保存的对话记录将被删除，且无法恢复。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('清空', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _msgs.clear();
      _seq = 0;
      _msgs.add(_welcome());
    });
    if (_sid.isNotEmpty) {
      await AiSession.save(AiSession(
        id: _sid,
        title: '新对话',
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ));
    }
    await _reloadSessions();
    if (mounted) _toast('当前会话已清空');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String raw) async {
    final String text = raw.trim();
    if (text.isEmpty) return;

    final int replyId = _seq++;
    setState(() {
      _msgs.add(AiMessage(
        id: _seq++,
        fromUser: true,
        parts: <AiPart>[AiTextPart(text)],
      ));
      _msgs.add(AiMessage(id: replyId, fromUser: false, pending: true));
    });
    _input.clear();
    _scrollToEnd();
    _persist();

    _timer?.cancel();

    List<AiPart> parts;
    if (_provider.configured) {
      // 已配置供应商 -> 走真实 API（流式增量刷新）
      await _remoteReplyStream(replyId, text);
      if (!mounted) return;
      _scrollToEnd();
      _persist();
      return;
    } else {
      // 未配置 -> 本地规则（离线可用，且不花钱）
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      parts = _compose(text);
    }

    if (!mounted) return;
    final int i = _msgs.indexWhere((AiMessage m) => m.id == replyId);
    if (i < 0) return;
    setState(() {
      _msgs[i] = AiMessage(id: replyId, fromUser: false, parts: parts);
    });
    _scrollToEnd();
    _persist();
  }

  /// 从生日算年龄（Profile 只有 birth 字段）
  int _ageOf(Profile p) {
    final DateTime? b = DateTime.tryParse(p.birth);
    if (b == null) return 0;
    final DateTime now = DateTime.now();
    int age = now.year - b.year;
    if (now.month < b.month ||
        (now.month == b.month && now.day < b.day)) {
      age -= 1;
    }
    return age.clamp(0, 120);
  }

  /// 把本机真实数据压成一段摘要，作为上下文发给模型
  String _dataDigest() {
    final LocalRepository repo = LocalRepository.I;
    final Profile p = context.read<ProfileModel>().profile;
    final DateTime today = DateTime.now();
    final List<DiaryItem> foods = repo.foodOf(today);
    final List<DiaryItem> sports = repo.sportOf(today);
    final double intake =
        foods.fold<double>(0, (double a, DiaryItem b) => a + b.calorie);
    final double burn =
        sports.fold<double>(0, (double a, DiaryItem b) => a + b.calorie);
    final double protein =
        foods.fold<double>(0, (double a, DiaryItem b) => a + b.protein);
    final double carb =
        foods.fold<double>(0, (double a, DiaryItem b) => a + b.carbohydrate);
    final double fat =
        foods.fold<double>(0, (double a, DiaryItem b) => a + b.fat);

    final StringBuffer sb = StringBuffer()
      ..writeln('[本机数据]')
      ..writeln('日期：${LocalRepository.dateKey(today)}')
      ..writeln('档案：${p.sex == 1 ? "男" : "女"} ${_ageOf(p)} 岁，'
          '身高 ${p.height.toStringAsFixed(0)}cm，'
          '体重 ${p.weight.toStringAsFixed(1)}kg，'
          '目标 ${p.targetWeight.toStringAsFixed(1)}kg')
      ..writeln('每日热量预算：${p.caloriePlan.toStringAsFixed(0)} kcal')
      ..writeln('今日摄入：${intake.toStringAsFixed(0)} kcal'
          '（蛋白 ${protein.toStringAsFixed(0)}g / 碳水 ${carb.toStringAsFixed(0)}g / '
          '脂肪 ${fat.toStringAsFixed(0)}g），共 ${foods.length} 条记录')
      ..writeln('今日运动消耗：${burn.toStringAsFixed(0)} kcal，共 ${sports.length} 条记录')
      ..writeln('今日饮水：${repo.waterOf(today)} ml（目标 ${p.waterPlan} ml）')
      ..writeln('断食：${repo.fastingHoursOf(today).toStringAsFixed(1)} 小时')
      ..writeln('连续记录：${repo.streakDays()} 天，累计 ${repo.recordedDates().length} 天');

    if (foods.isNotEmpty) {
      sb.writeln('今日食物：${foods.take(12).map((DiaryItem e) =>
          '${e.foodName} ${e.gram.toStringAsFixed(0)}g/${e.calorie.toStringAsFixed(0)}kcal').join('、')}');
    }
    final List<BodyData> body = repo.bodyRecords();
    if (body.isNotEmpty) {
      final BodyData last = body.last;
      sb.writeln('最近体重记录：${last.recordDate} ${last.weight.toStringAsFixed(1)}kg，'
          '体脂 ${last.fatRate.toStringAsFixed(1)}%');
    }
    return sb.toString();
  }

  /// 取最近若干轮对话作为上下文
  List<ChatMessage> _history() {
    final List<ChatMessage> out = <ChatMessage>[];
    for (final AiMessage m in _msgs) {
      if (m.pending) continue;
      final String t = m.plainText.trim();
      if (t.isEmpty) continue;
      out.add(ChatMessage(m.fromUser ? 'user' : 'assistant', t));
    }
    // 只保留最后 8 条，控制 token
    if (out.length > 8) return out.sublist(out.length - 8);
    return out;
  }

  /// 调用真实供应商（流式）
  Future<void> _remoteReplyStream(int replyId, String q) async {
    final DateTime started = DateTime.now();
    final StringBuffer buf = StringBuffer();
    DateTime lastPaint = DateTime.fromMillisecondsSinceEpoch(0);

    void paint() {
      if (!mounted) return;
      final int i = _msgs.indexWhere((AiMessage m) => m.id == replyId);
      if (i < 0) return;
      setState(() {
        _msgs[i] = AiMessage(
          id: replyId,
          fromUser: false,
          parts: <AiPart>[AiTextPart(buf.toString())],
        );
      });
    }

    try {
      final String whole = await AiClient(_provider).chatStream(
        <ChatMessage>[
          ChatMessage('user', _dataDigest()),
          ..._history(),
          ChatMessage('user', q),
        ],
        onDelta: (String delta) {
          buf.write(delta);
          // 节流：最多每 80ms 重绘一次，避免长文疯狂 setState
          final DateTime now = DateTime.now();
          if (now.difference(lastPaint).inMilliseconds >= 80) {
            lastPaint = now;
            paint();
          }
        },
      );

      final int ms = DateTime.now().difference(started).inMilliseconds;
      if (!mounted) return;
      final int i = _msgs.indexWhere((AiMessage m) => m.id == replyId);
      if (i < 0) return;
      setState(() {
        _msgs[i] = AiMessage(
          id: replyId,
          fromUser: false,
          parts: <AiPart>[
            AiThoughtPart(
              steps: <String>[
                '整理本机数据摘要（今日饮食、运动、饮水、断食、体重）',
                '流式请求 ${_provider.displayName} · ${_provider.model}',
                '共收到 ${(whole.length / 1024).toStringAsFixed(1)} KB',
              ],
              elapsedMs: ms,
            ),
            AiTextPart(whole.trim()),
          ],
        );
      });
    } on AiException catch (e) {
      if (!mounted) return;
      final int i = _msgs.indexWhere((AiMessage m) => m.id == replyId);
      if (i < 0) return;
      setState(() {
        _msgs[i] = AiMessage(
          id: replyId,
          fromUser: false,
          parts: <AiPart>[
            AiTextPart('AI 请求失败：${e.message}\n\n'
                '可在「我的 → AI 供应商」里检查端点、密钥与模型。'),
            const AiActionPart(label: '打开 AI 供应商配置', action: 'open_ai_provider'),
          ],
        );
      });
    } catch (e) {
      if (!mounted) return;
      final int i = _msgs.indexWhere((AiMessage m) => m.id == replyId);
      if (i < 0) return;
      setState(() {
        _msgs[i] = AiMessage(
          id: replyId,
          fromUser: false,
          parts: <AiPart>[
            AiTextPart('AI 请求失败：$e\n\n可在「我的 → AI 供应商」里检查配置。'),
            const AiActionPart(label: '打开 AI 供应商配置', action: 'open_ai_provider'),
          ],
        );
      });
    }
  }

  /// 本地规则 + 真实数据 -> 分区
  List<AiPart> _compose(String q) {
    final LocalRepository repo = LocalRepository.I;
    final Profile p = context.read<ProfileModel>().profile;
    final DateTime today = DateTime.now();

    final double intake =
        repo.foodOf(today).fold<double>(0, (double a, b) => a + b.calorie);
    final double protein =
        repo.foodOf(today).fold<double>(0, (double a, b) => a + b.protein);
    final double remain =
        (p.caloriePlan - intake).clamp(-9999, 9999).toDouble();
    final int streak = repo.streakDays();
    final Map<String, dynamic> fasting = repo.fastingState();

    final List<AiPart> parts = <AiPart>[
      AiThoughtPart(
        steps: <String>[
          '读取今日饮食记录（共 ${repo.foodOf(today).length} 条）',
          '比对每日预算 ${p.caloriePlan.toStringAsFixed(0)} kcal',
          '核对蛋白质目标与连续记录天数',
        ],
        elapsedMs: 900,
      ),
    ];

    if (q.contains('断食')) {
      final int hours = (fasting['planHours'] as int?) ?? 16;
      parts.add(AiTextPart(
        '$hours:${24 - hours} 断食窗口里可以喝：白开水、气泡水、黑咖啡、'
        '无糖茶、淡盐水。\n'
        '建议避开：奶茶、果汁、加奶咖啡——它们都会带来额外热量，也会打断空腹状态。\n'
        '如果出现心慌、手抖、出冷汗，请立刻结束断食并补充少量碳水。',
      ));
      parts.add(AiCardPart(
        AiCardData(
          kind: AiCardKind.fasting,
          title: '当前断食计划',
          rows: <AiCardRow>[
            AiCardRow(
              label: '断食窗口',
              value: '$hours 小时',
              emphasized: true,
            ),
            AiCardRow(
              label: '进食窗口',
              value: '${24 - hours} 小时',
            ),
            AiCardRow(
              label: '本周平均',
              value: repo
                  .fastingWeek()
                  .reduce((double a, double b) => a + b)
                  .toStringAsFixed(1),
              unit: '小时/天',
            ),
          ],
          footer: '断食期间热量摄入为 0，但水分与电解质仍需要补充。',
        ),
      ));
      return parts;
    }

    if (q.contains('蛋白')) {
      parts.add(AiTextPart(
        '给你三个高蛋白早餐方案：\n'
        '1. 鸡蛋 2 个 + 无糖豆浆 250ml ≈ 20g 蛋白\n'
        '2. 希腊酸奶 150g + 蓝莓 + 燕麦 30g ≈ 18g 蛋白\n'
        '3. 全麦吐司 2 片 + 鸡胸肉 80g ≈ 24g 蛋白\n'
        '早餐蛋白建议占全天 30%，约 25~30g，饱腹感会明显更好。',
      ));
      parts.add(AiCardPart(
        AiCardData(
          kind: AiCardKind.food,
          title: '今天的蛋白质进度',
          rows: <AiCardRow>[
            AiCardRow(
              label: '已摄入',
              value: protein.toStringAsFixed(1),
              unit: 'g',
              emphasized: true,
            ),
            AiCardRow(
              label: '建议目标',
              value: (p.caloriePlan * p.proteinPercent / 4).toStringAsFixed(0),
              unit: 'g',
            ),
            AiCardRow(
              label: '今日摄入',
              value: intake.toStringAsFixed(0),
              unit: 'kcal',
            ),
          ],
          footer: '数据来自本机记录，不会上传。',
        ),
      ));
      return parts;
    }

    if (q.contains('超标') || q.contains('热量') || q.contains('分析')) {
      final String verdict = remain >= 0
          ? '还在预算内，剩余 ${remain.toStringAsFixed(0)} kcal'
          : '已超出预算 ${(-remain).toStringAsFixed(0)} kcal';
      parts.add(AiTextPart(
        '我看了下你今天的记录：\n'
        '· 已摄入 ${intake.toStringAsFixed(0)} kcal，预算 ${p.caloriePlan.toStringAsFixed(0)} kcal\n'
        '· $verdict\n'
        '· 已连续记录 $streak 天，节奏保持得不错。\n'
        '${remain >= 0 ? '晚餐建议以优质蛋白 + 蔬菜为主，主食控制在半碗。' : '明天早餐减掉一份主食，单日缺口就能补回来。'}',
      ));
      parts.add(AiCardPart(
        AiCardData(
          kind: AiCardKind.targets,
          title: '今日热量概览',
          rows: <AiCardRow>[
            AiCardRow(
              label: '预算',
              value: p.caloriePlan.toStringAsFixed(0),
              unit: 'kcal',
            ),
            AiCardRow(
              label: '已摄入',
              value: intake.toStringAsFixed(0),
              unit: 'kcal',
            ),
            AiCardRow(
              label: remain >= 0 ? '还可摄入' : '已超出',
              value: remain.abs().toStringAsFixed(0),
              unit: 'kcal',
              emphasized: true,
            ),
            AiCardRow(
              label: '目标体重',
              value: p.targetWeight.toStringAsFixed(1),
              unit: 'kg',
            ),
          ],
          footer: '计算基于 Mifflin-St Jeor 公式与本机档案，仅供参考。',
        ),
      ));
      return parts;
    }

    parts.add(AiTextPart(
      '收到。我先把今天的情况放在这里，你可以继续追问具体某一餐或某个营养素。\n'
      '需要更细的分析，可以说「分析今天的晚餐」或「蛋白质够不够」。',
    ));
    parts.add(AiCardPart(
      AiCardData(
        kind: AiCardKind.health,
        title: '今日概况',
        rows: <AiCardRow>[
          AiCardRow(
            label: '热量',
            value: intake.toStringAsFixed(0),
            unit: 'kcal',
            emphasized: true,
          ),
          AiCardRow(
            label: '蛋白质',
            value: protein.toStringAsFixed(0),
            unit: 'g',
          ),
          AiCardRow(
            label: '连续记录',
            value: '$streak',
            unit: '天',
          ),
        ],
        footer: '本地无限制版：对话不限次数，数据不出本机。',
      ),
    ));
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          _header(l),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(child: _messageList()),
          _suggestionBar(),
          _inputBar(l),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: <Widget>[
          Image.asset(
            'assets/images/3.0x/ai_icon_green_24.png',
            width: 22,
            height: 22,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.auto_awesome,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 6),
          Text('AI Health Agent', style: AppTextStyle.titleMedium),
          const SizedBox(width: 6),
          const PillTag(text: 'beta', color: AppColors.info),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.primaryPale),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.all_inclusive,
                    size: 13, color: AppColors.primaryDeep),
                const SizedBox(width: 3),
                Text(
                  '无限次',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _openProviderPage,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: _provider.configured
                    ? AppColors.primaryWash
                    : const Color(0xFFF1F3F2),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _provider.configured
                      ? AppColors.primaryPale
                      : AppColors.divider,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    _provider.configured
                        ? Icons.cloud_done_outlined
                        : Icons.offline_bolt_outlined,
                    size: 12,
                    color: _provider.configured
                        ? AppColors.primaryDeep
                        : AppColors.textHint,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _provider.configured
                        ? _provider.model
                        : '本地规则',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 10,
                      color: _provider.configured
                          ? AppColors.primaryDeep
                          : AppColors.textHint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: '会话列表（${_sessions.length}）',
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            onPressed: _openSessionList,
            icon: const Icon(Icons.forum_outlined, color: AppColors.textHint),
          ),
          IconButton(
            tooltip: _provider.configured
                ? 'AI 供应商：${_provider.displayName} / ${_provider.model}'
                : '配置 AI 供应商（当前用本地规则回复）',
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            onPressed: _openProviderPage,
            icon: Icon(
              _provider.configured
                  ? Icons.tune_rounded
                  : Icons.tune_rounded,
              color: _provider.configured
                  ? AppColors.primary
                  : AppColors.textHint,
            ),
          ),
          IconButton(
            tooltip: '清空对话',
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_sweep_outlined,
                color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  /// 找某条 AI 回复对应的用户提问（用于「重新生成」）
  String? _questionFor(AiMessage msg) {
    final int idx = _msgs.indexOf(msg);
    if (idx <= 0) return null;
    for (int i = idx - 1; i >= 0; i--) {
      if (_msgs[i].fromUser) {
        final String q = _msgs[i].plainText.trim();
        return q.isEmpty ? null : q;
      }
    }
    return null;
  }

  /// 重新生成某条回复
  Future<void> _regenerate(AiMessage msg) async {
    final String? q = _questionFor(msg);
    if (q == null) return;
    final int i = _msgs.indexOf(msg);
    if (i < 0) return;

    setState(() {
      _msgs[i] = AiMessage(id: msg.id, fromUser: false, pending: true);
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final int idx = _msgs.indexWhere((AiMessage m) => m.id == msg.id);
    if (idx < 0) return;
    setState(() {
      _msgs[idx] = AiMessage(
        id: msg.id,
        fromUser: false,
        parts: _compose(q),
      );
    });
    _scrollToEnd();
    _persist();
  }

  Widget _messageList() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      itemCount: _msgs.length,
      itemBuilder: (BuildContext context, int i) {
        final AiMessage m = _msgs[i];
        if (m.fromUser) {
          return Align(
            alignment: Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.74,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[AppColors.primary, AppColors.primaryDeep],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Text(
                m.plainText,
                style: AppTextStyle.bodyMedium.copyWith(color: Colors.white),
              ),
            ),
          );
        }
        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.86,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AiPartRegistry.message(context, m),
                if (!m.pending &&
                    i == _msgs.length - 1 &&
                    _questionFor(m) != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: GestureDetector(
                      onTap: () => _regenerate(m),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.refresh,
                              size: 13, color: AppColors.textHint),
                          const SizedBox(width: 3),
                          Text(
                            '重新生成',
                            style: AppTextStyle.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textHint,
                            ),
                          ),
                          const SizedBox(width: 14),
                          GestureDetector(
                            onTap: () => _copyMessage(m),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(Icons.copy_all_outlined,
                                    size: 13, color: AppColors.textHint),
                                const SizedBox(width: 3),
                                Text(
                                  '复制',
                                  style: AppTextStyle.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _suggestionBar() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) => GestureDetector(
          onTap: () => _send(_suggestions[i]),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.primaryPale),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.auto_awesome,
                    size: 12, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  _suggestions[i],
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputBar(AppLocalizations l) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        8,
        14,
        10 + MediaQuery.of(context).padding.bottom * 0,
      ),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () async {
              if (!_provider.configured) {
                _toast('请先到「我的 → AI 供应商」配置模型，再使用拍照识食');
                return;
              }
              final bool? saved = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => const AiFoodPhotoPage(initialPeriod: 2),
                ),
              );
              if (saved == true && mounted) {
                _restoreFromCurrentSession();
                setState(() {});
              }
            },
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Icon(Icons.photo_camera_outlined,
                  size: 18, color: AppColors.primaryDeep),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: TextField(
                controller: _input,
                style: AppTextStyle.bodyMedium,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: l.aiInputHint,
                  hintStyle: AppTextStyle.bodyMedium
                      .copyWith(color: AppColors.textHint),
                ),
                onSubmitted: _send,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _send(_input.text),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[AppColors.primary, AppColors.primaryDeep],
                ),
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.arrow_upward, size: 19, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
