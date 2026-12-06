import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

/// 国际化基类 — 对应原工程 `package:fitness/l10n/app_localizations.dart`。
///
/// 原工程由 `flutter gen-l10n` 生成，支持 zh / en / ja / ko 四种语言。
/// 文案取自 `libapp.so` 中提取的真实字符串（见 `analysis/cjk_clean.txt`）。
abstract class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizationsZh(Locale('zh'));

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // ── 通用 ────────────────────────────────────────────────────
  String get appName;
  String get cancel;
  String get confirm;
  String get save;
  String get delete;
  String get edit;
  String get done;
  String get retry;
  String get loading;
  String get networkError;
  String get noData;
  String get search;
  String get more;
  String get close;

  // ── 单位 ────────────────────────────────────────────────────
  String get kcal;
  String get gram;
  String get milliliter;
  String get kilogram;
  String get centimeter;
  String get minute;
  String get hour;

  // ── 底部导航 ────────────────────────────────────────────────
  String get tabHome;
  String get tabRecipe;
  String get tabAi;
  String get tabFasting;
  String get tabMe;

  // ── 首页 / 饮食 ─────────────────────────────────────────────
  String get todayIntake;
  String get budget;
  String get consumed;
  String get remaining;
  String get exercise;
  String get breakfast;
  String get lunch;
  String get dinner;
  String get snack;
  String get addFood;
  String get addSport;
  String get addWater;
  String get carbohydrate;
  String get protein;
  String get fat;
  String get dietaryFiber;
  String get sodium;
  String get quickRecord;
  String get recentlyUsed;
  String get collected;
  String get customFood;

  // ── 断食 ────────────────────────────────────────────────────
  String get fasting;
  String get fastingStart;
  String get fastingEnd;
  String get fastingElapsed;
  String get fastingPlan;
  String get fastingRecord;
  String get fastingReset;
  String get fastingEating;
  String get fastingFasting;

  // ── 食谱 ────────────────────────────────────────────────────
  String get recipe;
  String get recipeRecommend;
  String get myRecipe;
  String get createRecipe;
  String get aiRecipe;
  String get recipeDetail;
  String get startRecipe;

  // ── AI ──────────────────────────────────────────────────────
  String get aiAssistant;
  String get aiBattery;
  String get aiPhotoRecognition;
  String get aiNutritionAnalyse;
  String get aiHealthReport;
  String get aiThinking;
  String get aiInputHint;
  String get aiBatteryLow;

  // 说明：以下与账号/会员/积分相关的词条在「本地无限制版」中已不再使用，
  // 保留声明仅为兼容 en/ja/ko 的继承结构，UI 层不再调用。
  // ── 我的 ────────────────────────────────────────────────────
  String get me;
  String get profile;
  String get myPlan;
  String get bodyData;
  String get deviceManager;
  String get vip;
  String get integral;
  String get inviteFriend;
  String get settings;
  String get about;
  String get help;
  String get logout;
  String get accountSafe;
  String get regionLanguage;
  String get unitSetting;

  // ── 身体数据 ────────────────────────────────────────────────
  String get weight;
  String get height;
  String get bmi;
  String get bodyFatRate;
  String get targetWeight;
  String get basalMetabolism;
  String get bodyAge;

  // ── 登录 ────────────────────────────────────────────────────
  String get login;
  String get loginByPhone;
  String get phoneNumber;
  String get smsCode;
  String get getSmsCode;
  String get agreeProtocol;
  String get userAgreement;
  String get privacyPolicy;

  // ── 声明（真实文案）────────────────────────────────────────
  String get disclaimerNutrition;
  String get disclaimerRecipe;
  String get disclaimerBmi;
  String get disclaimerAiLink;

  /// 从键取文案（用于动态 key）
  String t(String key) => switch (key) {
        'cancel' => cancel,
        'confirm' => confirm,
        'save' => save,
        'delete' => delete,
        _ => key,
      };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      <String>['zh', 'en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'zh':
      return const AppLocalizationsZh(Locale('zh'));
    case 'en':
      return const AppLocalizationsEn(Locale('en'));
    case 'ja':
      return const AppLocalizationsJa(Locale('ja'));
    case 'ko':
      return const AppLocalizationsKo(Locale('ko'));
  }
  return const AppLocalizationsZh(Locale('zh'));
}

/// 语言可选列表（`我的 - 地区与语言`）
class AppLanguage {
  const AppLanguage(this.code, this.label, this.nativeLabel);

  final String code;
  final String label;
  final String nativeLabel;

  static const List<AppLanguage> all = <AppLanguage>[
    AppLanguage('zh', '简体中文', '简体中文'),
    AppLanguage('en', 'English', 'English'),
    AppLanguage('ja', '日本語', '日本語'),
    AppLanguage('ko', '한국어', '한국어'),
  ];
}
