import 'package:flutter/material.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/text_style.dart';
import '../../../widget/styled_text.dart';
import '../models/ai_models.dart';
import 'cards/ai_cards.dart';

/// 分区注册表 —— 对应原工程 `pages/aiAgent/widgets/ai_part_registry.dart`
/// + `ai_part_views.dart`。
///
/// 设计意图（复刻自原应用）：AI 回复不是一段纯文本，而是若干 **part**；
/// 消息流只负责产出 part，渲染交给注册表按 `AiPartType` 分派。
/// 新增一种卡片只需在 [AiPartCards] 里加一个分支，不必改动消息列表。
class AiPartRegistry {
  AiPartRegistry._();

  /// 单个分区 -> Widget
  static Widget build(BuildContext context, AiPart part) {
    switch (part.type) {
      case AiPartType.text:
        return _TextView(part: part as AiTextPart);
      case AiPartType.thought:
        return _ThoughtView(part: part as AiThoughtPart);
      case AiPartType.card:
        return AiPartCards.build(context, (part as AiCardPart).data);
      case AiPartType.url:
        return AiUrlCard(part: part as AiUrlPart);
      case AiPartType.action:
        return _ActionView(part: part as AiActionPart);
    }
  }

  /// 整条消息 -> 分区列表
  static Widget message(BuildContext context, AiMessage msg) {
    if (msg.pending && msg.parts.isEmpty) return const AiTypingDots();
    return Column(
      crossAxisAlignment:
          msg.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        for (final AiPart p in msg.parts) build(context, p),
        if (msg.pending)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: AiTypingDots(),
          ),
      ],
    );
  }
}

/// 正文分区
class _TextView extends StatelessWidget {
  const _TextView({required this.part});

  final AiTextPart part;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: StyledText(
        part.text,
        style: AppTextStyle.bodyMedium.copyWith(height: 1.6),
        onLinkTap: (String key, String text) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('$text（$key）')));
        },
      ),
    );
  }
}

/// 思考步骤分区 —— 对应 `ai_thought_steps.dart`
class _ThoughtView extends StatefulWidget {
  const _ThoughtView({required this.part});

  final AiThoughtPart part;

  @override
  State<_ThoughtView> createState() => _ThoughtViewState();
}

class _ThoughtViewState extends State<_ThoughtView> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final AiThoughtPart p = widget.part;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.primaryWash.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: <Widget>[
                Icon(
                  p.running ? Icons.autorenew : Icons.check_circle_outline,
                  size: 13,
                  color: AppColors.primaryDeep,
                ),
                const SizedBox(width: 5),
                Text(
                  p.running
                      ? '思考中…'
                      : '已思考 ${(p.elapsedMs / 1000).toStringAsFixed(1)}s',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 15,
                  color: AppColors.primaryDeep,
                ),
              ],
            ),
          ),
          if (_expanded)
            for (final String step in p.steps)
              Padding(
                padding: const EdgeInsets.only(top: 5, left: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('· ',
                        style: AppTextStyle.caption.copyWith(fontSize: 11)),
                    Expanded(
                      child: Text(
                        step,
                        style: AppTextStyle.caption.copyWith(
                          fontSize: 11,
                          height: 1.5,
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

/// 快捷动作分区
class _ActionView extends StatelessWidget {
  const _ActionView({required this.part});

  final AiActionPart part;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('执行：${part.action}'))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryWash,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.primaryPale),
          ),
          child: Text(
            part.label,
            style: AppTextStyle.label.copyWith(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// 打字动效 —— 对应 `ai_typing_dots.dart`
class AiTypingDots extends StatefulWidget {
  const AiTypingDots({super.key});

  @override
  State<AiTypingDots> createState() => _AiTypingDotsState();
}

class _AiTypingDotsState extends State<AiTypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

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
          final double phase = (_ctrl.value + i * 0.18) % 1.0;
          final double t = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Transform.translate(
              offset: Offset(0, -4 * t),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.4 + 0.6 * t),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
