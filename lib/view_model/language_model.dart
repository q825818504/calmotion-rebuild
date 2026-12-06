import 'package:flutter/material.dart';

import '../constant/constant.dart';
import '../l10n/app_localizations.dart';

/// 语言 / 地区状态 — 对应原工程 `package:fitness/bean/LanguageBean.dart`
/// + `view_model/language_model.dart`。
///
/// `libapp.so` 证据：`LanguageBean`、`RegionBean`、`get:languageModel`，
/// 以及 `地区设置将影响 [食物数据库] 来源，请正确设置地区` 文案。
class LanguageModel extends ChangeNotifier {
  LanguageModel({Locale locale = const Locale('zh'), String region = 'CN'})
      : _locale = locale,
        _region = region;

  Locale _locale;
  String _region;

  Locale get locale => _locale;
  String get region => _region;

  String get languageCode => _locale.languageCode;

  static const List<Locale> supported = AppLocalizations.supportedLocales;

  static const List<RegionBean> regions = <RegionBean>[
    RegionBean('CN', '中国大陆', 'zh'),
    RegionBean('HK', '中国香港', 'zh'),
    RegionBean('TW', '中国台湾', 'zh'),
    RegionBean('US', 'United States', 'en'),
    RegionBean('GB', 'United Kingdom', 'en'),
    RegionBean('JP', '日本', 'ja'),
    RegionBean('KR', '대한민국', 'ko'),
    RegionBean('SG', 'Singapore', 'en'),
    RegionBean('MY', 'Malaysia', 'en'),
    RegionBean('AU', 'Australia', 'en'),
    RegionBean('CA', 'Canada', 'en'),
  ];

  RegionBean get regionBean => regions.firstWhere(
        (RegionBean r) => r.code == _region,
        orElse: () => regions.first,
      );

  static LanguageModel fromCode(int code, {String region = 'CN'}) {
    if (code < 0 || code >= supported.length) {
      return LanguageModel(region: region);
    }
    return LanguageModel(locale: supported[code], region: region);
  }

  static int codeOf(Locale l) => supported.indexWhere(
        (Locale s) => s.languageCode == l.languageCode,
      );

  void setLocale(Locale value) {
    if (_locale.languageCode == value.languageCode) return;
    _locale = value;
    notifyListeners();
  }

  void setRegion(String code) {
    if (_region == code) return;
    _region = code;
    notifyListeners();
  }

  /// 地区切换可联动语言（原工程行为：设置地区后推荐对应食物库）
  void setRegionAndMaybeLocale(String code) {
    _region = code;
    final RegionBean bean = regionBean;
    final Locale target = Locale(bean.language);
    if (_locale.languageCode != target.languageCode &&
        supported.any((Locale l) => l.languageCode == target.languageCode)) {
      _locale = target;
    }
    notifyListeners();
  }

  String get localeParam => switch (_locale.languageCode) {
        'ja' => 'ja',
        'ko' => 'ko',
        'en' => 'en',
        _ => 'zh',
      };

  String get docLocale => switch (_locale.languageCode) {
        'ja' => 'ja',
        'ko' => 'ko',
        'en' => 'en',
        _ => 'zh-cn',
      };

  String userAgreementUrl() => Constant.userAgreement(docLocale);
  String privacyPolicyUrl() => Constant.privacyPolicy(docLocale);
  String vipAgreementUrl() => Constant.vipAgreement(docLocale);
}

/// 地区
class RegionBean {
  const RegionBean(this.code, this.name, this.language);

  final String code;
  final String name;
  final String language;

  @override
  String toString() => '$name ($code)';
}
