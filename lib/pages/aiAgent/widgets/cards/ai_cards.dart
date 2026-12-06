import 'package:flutter/material.dart';

import '../../../../constant/app_colors.dart';
import '../../../../constant/text_style.dart';
import '../../../../widget/app_card.dart';
import '../../models/ai_models.dart';

/// 结构化卡片集 —— 对应原工程 `pages/aiAgent/widgets/cards/*`。
///
/// 原应用 AI 回复里的「卡片」是独立可点组件，本文件按 kind 提供渲染：
/// `food` `sport` `body` `fasting` `targets` `health` `unknown`。
class AiPartCards {
  AiPartCards._();

  static Widget build(BuildContext context, AiCardData data) {
    switch (data.kind) {
      case AiCardKind.food:
        return _MetricCard(
          data: data,
          accent: AppColors.carb,
          icon: Icons.restaurant_outlined,
          footerLabel: '查看饮食记录',
          onFooter: () => _noop(context, '饮食记录'),
        );
      case AiCardKind.sport:
        return _MetricCard(
          data: data,
          accent: AppColors.info,
          icon: Icons.directions_run,
          footerLabel: '查看运动记录',
          onFooter: () => _noop(context, '运动记录'),
        );
      case AiCardKind.body:
        return _MetricCard(
          data: data,
          accent: AppColors.protein,
          icon: Icons.monitor_weight_outlined,
          footerLabel: '查看身体数据',
          onFooter: () => _noop(context, '身体数据'),
        );
      case AiCardKind.fasting:
        return _MetricCard(
          data: data,
          accent: AppColors.primaryDeep,
          icon: Icons.timelapse_outlined,
          footerLabel: '打开断食器',
          onFooter: () => _noop(context, '断食器'),
        );
      case AiCardKind.targets:
        return _MetricCard(
          data: data,
          accent: AppColors.success,
          icon: Icons.flag_outlined,
          footerLabel: '调整目标',
          onFooter: () => _noop(context, '目标设置'),
        );
      case AiCardKind.health:
        return _MetricCard(
          data: data,
          accent: AppColors.warning,
          icon: Icons.favorite_border,
          footerLabel: '查看健康分析',
          onFooter: () => _noop(context, '健康分析'),
        );
      case AiCardKind.unknown:
        return _MetricCard(
          data: data,
          accent: AppColors.textHint,
          icon: Icons.widgets_outlined,
          footerLabel: '',
          onFooter: () {},
        );
    }
  }

  static void _noop(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what 入口：请在对应页签查看')));
  }
}

/// 通用指标卡：标题 + 若干行 + 可选脚注按钮
class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.data,
    required this.accent,
    required this.icon,
    required this.footerLabel,
    required this.onFooter,
  });

  final AiCardData data;
  final Color accent;
  final IconData icon;
  final String footerLabel;
  final VoidCallback onFooter;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.title.isEmpty ? '分析结果' : data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleSmall.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
          if (data.rows.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            for (final AiCardRow row in data.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        row.label,
                        style: AppTextStyle.caption.copyWith(fontSize: 11.5),
                      ),
                    ),
                    Text(
                      row.value,
                      style: (row.emphasized
                              ? AppTextStyle.numberSmall
                              : AppTextStyle.bodySmall)
                          .copyWith(
                        fontSize: row.emphasized ? 15 : 12,
                        color: row.emphasized
                            ? accent
                            : AppColors.textPrimary,
                        fontWeight:
                            row.emphasized ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    if (row.unit.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 2),
                      Text(
                        row.unit,
                        style: AppTextStyle.caption.copyWith(fontSize: 9.5),
                      ),
                    ],
                  ],
                ),
              ),
          ],
          if (data.footer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                data.footer,
                style: AppTextStyle.caption.copyWith(fontSize: 10.5),
              ),
            ),
          if (footerLabel.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onFooter,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: <Widget>[
                  Text(
                    footerLabel,
                    style: AppTextStyle.caption.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 14, color: accent),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 外链卡 —— 对应 `cards/url_card.dart`
class AiUrlCard extends StatelessWidget {
  const AiUrlCard({super.key, required this.part});

  final AiUrlPart part;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 6),
      onTap: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('将在浏览器打开：${part.url}'))),
      child: Row(
        children: <Widget>[
          const Icon(Icons.link, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  part.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                ),
                if (part.desc.isNotEmpty)
                  Text(
                    part.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                  ),
              ],
            ),
          ),
          const Icon(Icons.open_in_new, size: 14, color: AppColors.textHint),
        ],
      ),
    );
  }
}
