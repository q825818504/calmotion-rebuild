import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 文本样式 — 对应原工程 `lib/constant/text_style.dart`。
///
/// 字体族取自 `FontManifest.json`：
/// - `LXGW 975 Yuan SC`（400/500/700）
/// - `AlibabaHealth`（45R/85B）
class AppTextStyle {
  AppTextStyle._();

  static const String fontPrimary = 'LXGW 975 Yuan SC';
  static const String fontHealth = 'AlibabaHealth';

  static const List<String> fallback = <String>['AlibabaHealth', 'Roboto'];

  static TextStyle _base(
    double size,
    FontWeight weight, {
    Color color = AppColors.textPrimary,
    double? height,
  }) =>
      TextStyle(
        fontFamily: fontPrimary,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  /// 数据大数字（热量环中央、体重等）
  static TextStyle get numberHuge =>
      _base(44, FontWeight.w700, height: 1.05);
  static TextStyle get numberBig => _base(34, FontWeight.w700, height: 1.1);
  static TextStyle get numberMedium => _base(24, FontWeight.w700, height: 1.15);
  static TextStyle get numberSmall => _base(18, FontWeight.w700, height: 1.2);

  static TextStyle get titleLarge => _base(22, FontWeight.w700, height: 1.3);
  static TextStyle get titleMedium => _base(18, FontWeight.w700, height: 1.3);
  static TextStyle get titleSmall => _base(16, FontWeight.w600, height: 1.3);

  static TextStyle get bodyLarge => _base(16, FontWeight.w400, height: 1.45);
  static TextStyle get bodyMedium => _base(14, FontWeight.w400, height: 1.45);
  static TextStyle get bodySmall => _base(12, FontWeight.w400, height: 1.45);

  static TextStyle get label => _base(13, FontWeight.w500, height: 1.3);
  static TextStyle get caption =>
      _base(11, FontWeight.w400, color: AppColors.textHint, height: 1.3);

  static TextStyle get button => _base(16, FontWeight.w600, height: 1.2);

  static TextStyle get tab => _base(11, FontWeight.w500, height: 1.1);

  /// 单位后缀（kcal、g、ml、kg）
  static TextStyle get unit =>
      _base(12, FontWeight.w500, color: AppColors.textSecondary, height: 1.1);

  /// 金币 / 数字（等宽感）
  static const TextStyle numericTabular = TextStyle(
    fontFamily: fontHealth,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
}
