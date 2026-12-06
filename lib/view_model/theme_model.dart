import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constant/app_colors.dart';
import '../constant/constant.dart';
import '../constant/text_style.dart';

/// 主题模型 — 对应原工程 `lib/view_model/theme_model.dart`。
///
/// 原工程证据（`libapp.so` 字符串）：`ThemeModel`、`ThemeMode.`、`useMaterial3`、
/// `ColorScheme.fromSeed`、`fontFamily`、`fontFamilyFallback`、
/// `primaryColor`、`textTheme`、`get:themeModel`。
class ThemeModel extends ChangeNotifier {
  ThemeModel(this._mode);

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  /// 切换外观（本地版不联网，直接内存生效；持久化由调用方写入）
  void setMode(ThemeMode next) {
    if (_mode == next) return;
    _mode = next;
    notifyListeners();
  }

  static const List<ThemeMode> supported = <ThemeMode>[
    ThemeMode.system,
    ThemeMode.light,
    ThemeMode.dark,
  ];

  static String labelOf(ThemeMode m) => switch (m) {
        ThemeMode.system => '跟随系统',
        ThemeMode.light => '浅色',
        ThemeMode.dark => '深色',
      };

  static ThemeModel fromCode(int code) => ThemeModel(
        code >= 0 && code < supported.length
            ? supported[code]
            : ThemeMode.system,
      );

  static int codeOf(ThemeMode m) => supported.indexOf(m);

  ThemeData get light => _build(Brightness.light);
  ThemeData get dark => _build(Brightness.dark);

  ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: AppColors.primary,
      surface: isDark ? const Color(0xFF15181A) : AppColors.surface,
      error: AppColors.error,
    );

    final Color textColor =
        isDark ? const Color(0xFFEDEDED) : AppColors.textPrimary;
    final Color secondary =
        isDark ? const Color(0xFFA6A6A6) : AppColors.textSecondary;
    final Color bg = isDark ? const Color(0xFF0F1113) : AppColors.background;

    final TextTheme textTheme = TextTheme(
      displayLarge: AppTextStyle.numberHuge.copyWith(color: textColor),
      displayMedium: AppTextStyle.numberBig.copyWith(color: textColor),
      displaySmall: AppTextStyle.numberMedium.copyWith(color: textColor),
      headlineMedium: AppTextStyle.titleLarge.copyWith(color: textColor),
      headlineSmall: AppTextStyle.titleMedium.copyWith(color: textColor),
      titleMedium: AppTextStyle.titleSmall.copyWith(color: textColor),
      titleSmall: AppTextStyle.label.copyWith(color: textColor),
      bodyLarge: AppTextStyle.bodyLarge.copyWith(color: textColor),
      bodyMedium: AppTextStyle.bodyMedium.copyWith(color: textColor),
      bodySmall: AppTextStyle.bodySmall.copyWith(color: secondary),
      labelLarge: AppTextStyle.button.copyWith(color: AppColors.textOnPrimary),
      labelMedium: AppTextStyle.tab.copyWith(color: secondary),
      labelSmall: AppTextStyle.caption.copyWith(color: secondary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: isDark ? const Color(0xFF26292B) : AppColors.divider,
      fontFamily: AppTextStyle.fontPrimary,
      fontFamilyFallback: AppTextStyle.fallback,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textColor,
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: AppTextStyle.titleMedium.copyWith(color: textColor),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF1B1F21) : AppColors.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        space: 1,
        thickness: 0.5,
        color: isDark ? const Color(0xFF26292B) : AppColors.divider,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor:
              AppColors.primaryLight.withValues(alpha: 0.5),
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: AppTextStyle.button,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: AppTextStyle.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyle.label.copyWith(color: AppColors.primary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1),
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: AppTextStyle.button.copyWith(color: AppColors.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1B1F21) : const Color(0xFFF4F6F5),
        hintStyle: AppTextStyle.bodyMedium.copyWith(color: AppColors.textHint),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
        errorStyle: AppTextStyle.caption.copyWith(color: AppColors.error),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? const Color(0xFF1B1F21) : AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF1B1F21) : AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: AppTextStyle.titleMedium.copyWith(color: textColor),
        contentTextStyle: AppTextStyle.bodyMedium.copyWith(color: secondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xE6333333),
        contentTextStyle: AppTextStyle.bodyMedium.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.primaryWash,
        circularTrackColor: isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.primaryWash,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> s) =>
            s.contains(WidgetState.selected) ? Colors.white : Colors.white),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> s) =>
            s.contains(WidgetState.selected)
                ? AppColors.primary
                : const Color(0xFFCFD4D1)),
        trackOutlineColor:
            const WidgetStatePropertyAll<Color>(Colors.transparent),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppTextStyle.titleSmall,
        unselectedLabelStyle: AppTextStyle.titleSmall.copyWith(
            color: AppColors.textSecondary, fontWeight: FontWeight.w400),
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppThemeTokens(),
      ],
    );
  }

  static const String appTitle = Constant.appName;
}

/// 主题令牌：把品牌色以 ThemeExtension 形式暴露给业务层
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens();

  Color get primary => AppColors.primary;
  Color get cardRadiusColor => AppColors.primaryWash;

  @override
  AppThemeTokens copyWith() => const AppThemeTokens();

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) => this;

  @override
  String toString() => 'AppThemeTokens()';
}
