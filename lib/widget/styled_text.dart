import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';

/// 富文本内联指令 —— 对应原工程 `package:fitness/widget/styled_text.dart`。
///
/// 原应用大量文案带内联指令，例如：
/// - `已阅读并同意<terms:《用户协议》>与<privacy:《隐私协议》>`
/// - `<link1:提交纠错> 由我们来完善，或者 <link2:自定义添加>`
/// - `也可<link1:点击此处搜索图片>，找到合适图片进行<highlight:截屏>`
/// - `暂无食谱，前往 <recommendMeal:食谱推荐> 挑选并使用`
///
/// 语法：`<key:text>`，`key` 为标识符，`text` 为展示文本。
/// 未匹配到指令时按普通文本渲染。
class StyledText extends StatelessWidget {
  const StyledText(
    this.raw, {
    super.key,
    this.style,
    this.linkStyle,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.onLinkTap,
    this.highlightColor = AppColors.primary,
  });

  /// 原始带指令文本
  final String raw;

  /// 基础样式
  final TextStyle? style;

  /// 指令片段样式（默认主色 + 下划线感）
  final TextStyle? linkStyle;

  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;

  /// 点击指令回调：`onLinkTap('terms')`
  final void Function(String key, String text)? onLinkTap;

  /// `highlight` 类指令的文字颜色
  final Color highlightColor;

  static final RegExp _pattern = RegExp(r'<([A-Za-z0-9_]+):([^<>]*)>');

  /// 解析结果（纯文本 + 片段），便于测试与复用
  static List<TextSpan> parse({
    required String raw,
    required TextStyle base,
    required Color highlightColor,
    void Function(String key, String text)? onTap,
    TextStyle? linkStyleOf,
  }) {
    final List<TextSpan> spans = <TextSpan>[];
    int cursor = 0;

    for (final RegExpMatch m in _pattern.allMatches(raw)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: raw.substring(cursor, m.start), style: base));
      }
      final String key = m.group(1) ?? '';
      final String text = m.group(2) ?? '';
      final bool isHighlight = key.toLowerCase().contains('highlight');
      final TextStyle s = isHighlight
          ? base.copyWith(
              color: highlightColor,
              fontWeight: FontWeight.w600,
              backgroundColor: highlightColor.withValues(alpha: 0.10),
            )
          : (linkStyleOf ?? base.copyWith(color: AppColors.primary));

      spans.add(TextSpan(
        text: text,
        style: s,
        recognizer: onTap == null
            ? null
            : (TapGestureRecognizer()..onTap = () => onTap(key, text)),
      ));
      cursor = m.end;
    }

    if (cursor < raw.length) {
      spans.add(TextSpan(text: raw.substring(cursor), style: base));
    }
    return spans;
  }

  /// 去掉指令，取纯文本（用于分享、复制、长度校验）
  static String strip(String raw) =>
      raw.replaceAllMapped(_pattern, (Match m) => m.group(2) ?? '');

  @override
  Widget build(BuildContext context) {
    final TextStyle base = style ?? AppTextStyle.bodyMedium;
    return Text.rich(
      TextSpan(
        children: parse(
          raw: raw,
          base: base,
          highlightColor: highlightColor,
          onTap: onLinkTap,
          linkStyleOf: linkStyle,
        ),
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
