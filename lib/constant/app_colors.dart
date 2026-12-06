import 'package:flutter/material.dart';

/// 品牌色板 — 逆向自 `images/svg/*.svg` 的 fill 定义与 `images/3.0x/*.png` 采样。
///
/// 证据来源：
/// - `#5CB370` 在 12 个 SVG 中作为主色出现（icon_gou / goal / fire / sport ...）
/// - `#4F4F4F` 在 14 个 SVG 中作为正文色出现
/// - `#797979` 次要文本、`#A0A0A0` 辅助文本、`#EEEEEE` 分隔线
/// - `#36AE52` / `#43A047` 深绿强调，`#A1E6B1` / `#CCF2D5` / `#E6FBEB` 浅绿容器
class AppColors {
  AppColors._();

  // ── 品牌主色 ────────────────────────────────────────────────
  static const Color primary = Color(0xFF5CB370);
  static const Color primaryDark = Color(0xFF43A047);
  static const Color primaryDeep = Color(0xFF36AE52);
  static const Color primaryLight = Color(0xFFA1E6B1);
  static const Color primaryPale = Color(0xFFCCF2D5);
  static const Color primaryWash = Color(0xFFE6FBEB);
  static const Color primarySurface = Color(0xFFE6F3E8);

  // ── 文本 ────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF4F4F4F);
  static const Color textSecondary = Color(0xFF797979);
  static const Color textHint = Color(0xFFA0A0A0);
  static const Color textDisabled = Color(0xFFC3C3C3);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textTitle = Color(0xFF303030);

  // ── 背景 / 分隔 ─────────────────────────────────────────────
  static const Color background = Color(0xFFF7F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color dividerDark = Color(0xFFE7E7E7);
  static const Color scrim = Color(0x66000000);

  // ── 营养三色（碳水/蛋白/脂肪）────────────────────────────────
  static const Color carb = Color(0xFFF2C14E);
  static const Color protein = Color(0xFF6CAAF2);
  static const Color fat = Color(0xFFF2966C);
  static const Color water = Color(0xFF49A6D7);

  // ── 语义色 ──────────────────────────────────────────────────
  static const Color success = Color(0xFF36AE52);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);
  static const Color errorSurface = Color(0xFFFFD8D6);
  static const Color info = Color(0xFF448AFF);

  // ── VIP / 签到 ──────────────────────────────────────────────
  static const Color vipGold = Color(0xFFF3C200);
  static const Color vipGoldLight = Color(0xFFFFD328);
  static const Color vipGoldDeep = Color(0xFFFFDA38);
  static const Color vipCream = Color(0xFFFFF1DC);
  static const Color vipCreamLight = Color(0xFFFFF2E5);

  // ── 登录 / 深色场景 ─────────────────────────────────────────
  static const Color darkSurface = Color(0xFF39322F);
  static const Color darkSurfaceLight = Color(0xFFD1CABB);

  // ── 第三方品牌 ──────────────────────────────────────────────
  static const Color wechat = Color(0xFF07C160);
  static const Color alipay = Color(0xFF1677FF);
  static const Color facebook = Color(0xFF1877F2);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color instagram = Color(0xFFE4405F);
  static const Color tiktok = Color(0xFF000000);
  static const Color redBook = Color(0xFFFF2442);

  // ── 热力图（热量/运动热力图）────────────────────────────────
  static const List<Color> heatmap = <Color>[
    Color(0xFFEBEDF0),
    Color(0xFFD4F1D7),
    Color(0xFFB1E4B4),
    Color(0xFF86CE97),
    Color(0xFF5CB370),
    Color(0xFF36AE52),
  ];

  static Color heat(int level) =>
      heatmap[level.clamp(0, heatmap.length - 1)];

  /// 浅色卡片辅助背景
  static Color tint(Color base, [double alpha = 0.10]) =>
      Color.alphaBlend(base.withValues(alpha: alpha), surface);
}
