import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';

/// 通用卡片 — 对应原工程 `lib/widget/base_bottom_sheet.dart` 的容器样式，
/// 以及 `NotchedCornerBox.dart` / `EditCard` 类卡片的 16pt 圆角 + 极浅投影。
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.color,
    this.radius = 16,
    this.onTap,
    this.border = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: AppColors.divider) : null,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1C2B22).withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// 区块标题（左标题 + 右操作）— 对应 `widget/food_name_bar_view.dart`
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.icon,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
          ],
          Text(title, style: AppTextStyle.titleSmall),
          const Spacer(),
          if (action != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Row(
                children: <Widget>[
                  Text(
                    action!,
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 空态 — 对应 `widget/empty_data_view.dart` / `EmpryImageView.dart`
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.asset = 'assets/images/3.0x/food_empty.png',
    this.text = '暂无数据',
    this.height = 160,
  });

  final String asset;
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset(asset, width: 96, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Text(text, style: AppTextStyle.caption),
        ],
      ),
    );
  }
}

/// 绿色主按钮 — 对应 `widget/green_button.dart`
class GreenButton extends StatelessWidget {
  const GreenButton({
    super.key,
    required this.text,
    this.onTap,
    this.loading = false,
    this.enable = true,
    this.height = 46,
    this.radius = 23,
  });

  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool enable;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bool active = enable && !loading && onTap != null;
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[AppColors.primary, AppColors.primaryDeep],
                )
              : null,
          color: active ? null : AppColors.primaryLight.withValues(alpha: 0.55),
        ),
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: AppTextStyle.button.copyWith(color: Colors.white),
              ),
      ),
    );
  }
}

/// 药丸标签 — 对应 `widget/food_tem_view.dart` 的 tag 样式
class PillTag extends StatelessWidget {
  const PillTag({
    super.key,
    required this.text,
    this.color = AppColors.primary,
    this.filled = false,
    this.icon,
  });

  final String text;
  final Color color;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 10, color: filled ? Colors.white : color),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: TextStyle(
              fontFamily: AppTextStyle.fontPrimary,
              fontSize: 10,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : color,
            ),
          ),
        ],
      ),
    );
  }
}
