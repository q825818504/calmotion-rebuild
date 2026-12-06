import 'dart:async';

import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../widget/app_card.dart';

/// AI 健康助理 — 对应原工程 `lib/pages/ai/AITab.dart`（底部第 3 个 tab，中间圆形按钮）。
/// 顶部 `AI Health Agent` + beta 标签 + AI 电量徽章；中部消息列表（AI 气泡 `primaryWash` 左下
/// 小圆角 / 用户气泡 `primary` 白字右下小圆角）；底部推荐问题 chips + 相机 / 输入框 / 主色渐变
/// 发送按钮。发送后本地电量 -1 → 「正在思考…」跳动点 → 1.2s 后替换成回复。
class AiTabPage extends StatefulWidget {
  const AiTabPage({super.key});

  @override
  State<AiTabPage> createState() => _AiTabPageState();
}

class _AiTabPageState extends State<AiTabPage> {
  static const List<String> _suggestions = <String>[
    '帮我分析今天的饮食',
    '我这周热量超标了吗',
    '推荐一份高蛋白早餐',
    '断食期间可以喝什么',
  ];

  static const String _batteryTip =
      'AI电量是使用CalMotion AI 时消耗的额度。根据任务复杂程度，每次对话消耗的电量可能不同。';

  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_Msg> _msgs = <_Msg>[];

  int _seq = 1;
  int _battery = 3;
  Timer? _timer;

  bool get _hasText => _input.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _msgs.add(const _Msg(0, _Kind.ai,
        text: '你好，我是你的 AI 健康助理。\n把吃的东西直接告诉我就行，我会帮你估算热量与营养，'
            '并给出下一步建议。\n例如：「早上两个鸡蛋、一杯无糖豆浆」。'));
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
        content: Text(msg, style: AppTextStyle.bodyMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating, margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    });
  }

  void _send(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) return;
    if (_battery <= 0) {
      _toast('本月 AI 电量已用完，开通 Premium 可继续对话');
      return;
    }

    final int pendingId = _seq++;
    final bool last = _battery - 1 == 0;
    setState(() {
      _battery -= 1;
      _msgs.add(_Msg(_seq++, _Kind.user, text: text));
      _msgs.add(_Msg(pendingId, _Kind.thinking));
      if (last) _msgs.add(_Msg(_seq++, _Kind.notice));
    });
    _input.clear();
    _scrollToEnd();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final int i = _msgs.indexWhere((_Msg m) => m.id == pendingId);
      if (i < 0) return;
      setState(() => _msgs[i] = _Msg(pendingId, _Kind.ai, text: _reply(text)));
      _scrollToEnd();
    });
  }

  String _reply(String q) {
    if (q.contains('断食')) {
      return '断食窗口里可以喝：白开水、气泡水、黑咖啡、无糖茶、淡盐水。\n建议避开：奶茶、果汁、'
          '加奶咖啡——它们都会带来额外热量，也会打断空腹状态。\n如果出现心慌、手抖、出冷汗，请立刻结束断食并补充少量碳水。';
    }
    if (q.contains('蛋白')) {
      return '给你三个高蛋白早餐方案：\n1. 鸡蛋 2 个 + 无糖豆浆 250ml ≈ 20g 蛋白\n'
          '2. 希腊酸奶 150g + 蓝莓 + 燕麦 30g ≈ 18g 蛋白\n3. 全麦吐司 2 片 + 鸡胸肉 80g ≈ 24g 蛋白\n'
          '早餐蛋白建议占全天 **30%**，约 25~30g，饱腹感会明显更好。';
    }
    if (q.contains('超标') || q.contains('热量')) {
      return '我看了下你这周的记录：\n· 周一至周五平均 **1 780 kcal**，都在预算内\n'
          '· 周六晚餐 1 240 kcal，单日超出约 **420 kcal**\n把周末晚餐改成「主食减半 + 多一份蔬菜」，'
          '下周缺口就能补回来。';
    }
    return '已为你记录：燕麦牛奶 1 碗 ≈ 210 kcal。今天还可以摄入 790 kcal，建议晚餐以蛋白质为主。';
  }

  Widget _header(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
      child: Row(children: <Widget>[
        Image.asset('assets/images/3.0x/ai_icon_green_24.png', width: 22, height: 22),
        const SizedBox(width: 6),
        Text('AI Health Agent', style: AppTextStyle.titleMedium),
        const SizedBox(width: 6),
        const PillTag(text: 'beta', color: AppColors.info),
        const Spacer(),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _toast(_batteryTip),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: AppColors.vipCream,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.vipGold.withValues(alpha: 0.4))),
            child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Text(l.aiBattery,
                  style: AppTextStyle.caption.copyWith(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(width: 3),
              const Icon(Icons.bolt_rounded, size: 13, color: AppColors.vipGold),
              Text('$_battery',
                  style: AppTextStyle.numberSmall.copyWith(fontSize: 13, color: AppColors.textPrimary)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _messageList(AppLocalizations l) {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      itemCount: _msgs.length,
      itemBuilder: (BuildContext context, int i) {
        final _Msg m = _msgs[i];
        if (m.kind == _Kind.user) return _Bubble(text: m.text, fromUser: true);
        if (m.kind == _Kind.thinking) return const _Bubble(fromUser: false, child: _TypingDots());
        if (m.kind == _Kind.notice) {
          return _QuotaNotice(text: l.aiBatteryLow, onTap: () => _toast('会员中心正在开发中，敬请期待'));
        }
        return _Bubble(text: m.text, fromUser: false);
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
                border: Border.all(color: AppColors.primaryPale)),
            child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              const Icon(Icons.auto_awesome, size: 12, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(_suggestions[i],
                  style: AppTextStyle.caption.copyWith(fontSize: 12, color: AppColors.primary)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _inputBar(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider, width: 0.5))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
        GestureDetector(
          onTap: () => _toast('AI 拍照识别需要相机权限'),
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.all(Radius.circular(13))),
            child: const Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.primary),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.divider)),
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              cursorColor: AppColors.primary,
              style: AppTextStyle.bodyMedium,
              onSubmitted: _send,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                hintText: l.aiInputHint,
                hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _hasText ? () => _send(_input.text) : null,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _hasText ? null : AppColors.divider,
                gradient: _hasText
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[AppColors.primaryLight, AppColors.primaryDeep])
                    : null),
            child: Icon(Icons.arrow_upward_rounded,
                size: 21, color: _hasText ? Colors.white : AppColors.textHint),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Column(children: <Widget>[
        _header(l),
        const Divider(height: 0.5, thickness: 0.5, color: AppColors.divider),
        Expanded(child: _messageList(l)),
        _suggestionBar(),
        const SizedBox(height: 8),
        _inputBar(l),
      ]),
    );
  }
}

enum _Kind { user, ai, thinking, notice }

class _Msg {
  const _Msg(this.id, this.kind, {this.text = ''});

  final int id;
  final _Kind kind;
  final String text;
}

/// 气泡：AI 带头像 + 左下小圆角；用户主色渐变 + 右下小圆角。
class _Bubble extends StatelessWidget {
  const _Bubble({required this.fromUser, this.text = '', this.child});

  final bool fromUser;
  final String text;
  final Widget? child;

  static const Radius _lg = Radius.circular(16);
  static const Radius _sm = Radius.circular(4);

  BorderRadius get _radius => BorderRadius.only(
        topLeft: _lg,
        topRight: _lg,
        bottomLeft: fromUser ? _lg : _sm,
        bottomRight: fromUser ? _sm : _lg,
      );

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTextStyle.bodyMedium
        .copyWith(color: fromUser ? Colors.white : AppColors.textPrimary, height: 1.5);
    final Widget body = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.74),
      padding: EdgeInsets.symmetric(
          horizontal: child != null ? 14 : 13, vertical: child != null ? 12 : 10),
      decoration: BoxDecoration(
        color: fromUser ? null : AppColors.primaryWash,
        gradient: fromUser
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[AppColors.primary, AppColors.primaryDeep])
            : null,
        borderRadius: _radius,
      ),
      child: child ?? Text.rich(TextSpan(children: _lite(text, style))),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: fromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!fromUser)
            Container(
              width: 26, height: 26,
              margin: const EdgeInsets.only(top: 2, right: 8),
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: AppColors.primaryWash, shape: BoxShape.circle),
              child: Image.asset('assets/images/3.0x/ai_icon_green_24.png', fit: BoxFit.contain),
            ),
          Flexible(child: body),
        ],
      ),
    );
  }

  /// 极简 markdown：仅识别 `**加粗**`，其余按纯文本（含换行）输出
  List<TextSpan> _lite(String src, TextStyle base) {
    final List<String> parts = src.split('**');
    return <TextSpan>[
      for (int i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
            text: parts[i],
            style: i.isOdd ? base.copyWith(fontWeight: FontWeight.w700) : base,
          ),
    ];
  }
}

/// 「正在思考…」三个上下跳动的圆点（900ms 一轮）
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (BuildContext context, Widget? _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(3, (int i) {
          final double phase = (_ctrl.value + i * 0.17) % 1.0;
          final double t = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Transform.translate(
              offset: Offset(0, -4 * t),
              child: Container(
                width: 7, height: 7,
                decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.4 + 0.6 * t),
                    shape: BoxShape.circle)),
            ),
          );
        }),
      ),
    );
  }
}

/// 额度不足提示 — 只在本地电量被扣到 0 的那一次插入一条
class _QuotaNotice extends StatelessWidget {
  const _QuotaNotice({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: AppColors.vipCream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.vipGold.withValues(alpha: 0.35))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          const Icon(Icons.bolt_rounded, size: 15, color: AppColors.vipGold),
          const SizedBox(width: 4),
          Text('AI 电量提醒', style: AppTextStyle.titleSmall.copyWith(fontSize: 13)),
          const Spacer(),
          GestureDetector(
            onTap: onTap,
            child: Text('开通 Premium',
                style: AppTextStyle.label
                    .copyWith(color: AppColors.vipGold, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(text, style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.55)),
      ]),
    );
  }
}
