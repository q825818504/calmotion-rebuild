/// 全局常量 — 对应原工程 `lib/constant/constant.dart` / `global.dart`。
///
/// 接口命名空间 `fitnessApi/<method>` 与域名证据来自 `libapp.so` 字符串表：
/// - `https://api.calheal.com/`
/// - `https://doc.calheal.com/{locale}/search?q=userAgreement`
/// - `https://wp.calheal.com/?p=481` / `?p=486` / `?p=637`
/// - `https://www.calheal.com/universal_link/fitness/wechat/`
class Constant {
  Constant._();

  // ── 环境 ────────────────────────────────────────────────────
  static const String appName = '食卡卡';
  static const String appNameEn = 'CalMotion';
  static const String packageName = 'com.jk.fitness';
  static const String versionName = '4.0.2';
  static const int versionCode = 294;

  /// 生产网关（逆向自 libapp.so）
  static const String baseUrlProd = 'https://api.calheal.com/';

  /// 文档站（用户协议 / 隐私政策 / 会员协议）
  static const String docHost = 'https://doc.calheal.com';
  static const String siteHost = 'https://wp.calheal.com';
  static const String wwwHost = 'https://www.calheal.com';

  /// 对象存储（七牛）
  static const String cdnHost = 'https://https7ny.calheal.com';

  /// 语音模型包
  static const String voiceModelUrl = '$cdnHost/sense_voice.zip';

  static const String supportEmail = 'support@calheal.com';

  /// 接口命名空间
  static const String apiNs = 'fitnessApi/';

  // ── 协议链接 ────────────────────────────────────────────────
  static String userAgreement(String locale) =>
      '$docHost/$locale/search?q=userAgreement';
  static String privacyPolicy(String locale) =>
      '$docHost/$locale/search?q=privacy';
  static String vipAgreement(String locale) =>
      '$docHost/$locale/search?q=vipAgreement';
  static const String icpHost = 'https://beian.miit.gov.cn/#/home';

  // ── 本地存储键 ──────────────────────────────────────────────
  static const String kToken = 'token';
  static const String kUserInfo = 'userInfo';
  static const String kThemeMode = 'themeMode';
  static const String kLocale = 'locale';
  static const String kRegion = 'region';
  static const String kFirstLaunch = 'firstLaunch';
  static const String kGuideDone = 'guideDone';
  static const String kConfigVersion = 'configVersion';
  static const String kLastSyncTime = 'lastSyncTime';

  // ── 饮食时段（foodPeriodType）────────────────────────────────
  static const int periodBreakfast = 1;
  static const int periodLunch = 2;
  static const int periodDinner = 3;
  static const int periodSnack = 4;

  // ── 断食计划 ────────────────────────────────────────────────
  static const List<List<int>> fastingPlans = <List<int>>[
    <int>[16, 8],
    <int>[18, 6],
    <int>[20, 4],
    <int>[14, 10],
    <int>[12, 12],
    <int>[24, 0],
    <int>[36, 12],
  ];

  // ── 营养配比（热量补记默认比例）──────────────────────────────
  static const double ratioCarb = 0.56;
  static const double ratioProtein = 0.16;
  static const double ratioFat = 0.28;

  // ── 单餐热量占比 ────────────────────────────────────────────
  static const double ratioBreakfast = 0.25;
  static const double ratioLunch = 0.40;
  static const double ratioDinner = 0.35;

  // ── 单位换算 ────────────────────────────────────────────────
  static const double kcalPerGramCarb = 4.0;
  static const double kcalPerGramProtein = 4.0;
  static const double kcalPerGramFat = 9.0;
  static const double kjPerKcal = 4.184;
  static const double gramPerOz = 28.3495231;
  static const double lbPerKg = 2.20462262;
  static const double cmPerInch = 2.54;

  // ── 分页 ────────────────────────────────────────────────────
  static const int pageSize = 20;
  static const int maxPhotoCount = 9;

  // ── 会员 ────────────────────────────────────────────────────
  static const int vipNone = 0;
  static const int vipPremium = 1;
  static const int vipPremiumPlus = 2;
}
