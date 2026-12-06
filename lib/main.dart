import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constant/constant.dart';
import 'l10n/app_localizations.dart';
import 'local/local_store.dart';
import 'pages/page_splash.dart';
import 'small_widget/record_widget_channel.dart';
import 'view_model/config_model.dart';
import 'view_model/hot_model.dart';
import 'view_model/language_model.dart';
import 'view_model/profile_model.dart';
import 'view_model/theme_model.dart';

/// 本地无限制版入口。
///
/// 与原版的区别：
/// - 没有登录/注册，首次启动即用
/// - 没有会员/付费，所有功能默认可用
/// - 不发起任何网络请求，数据全部落本地
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // 本地存储底座
  await LocalStore.init();
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  final ProfileModel profile = ProfileModel();
  await profile.ensureInitialized();

  final ThemeModel theme =
      ThemeModel.fromCode(prefs.getInt(Constant.kThemeMode) ?? 0);
  final LanguageModel language = LanguageModel.fromCode(
    prefs.getInt(Constant.kLocale) ?? 0,
    region: prefs.getString(Constant.kRegion) ?? profile.profile.region,
  );
  final ConfigModel config = ConfigModel();

  // 桌面小组件通道（纯本地，无网络）
  RecordWidgetChannel.init();

  runApp(CalMotionApp(
    profile: profile,
    theme: theme,
    language: language,
    config: config,
  ));
}

/// 应用根 —— 对应原工程 `lib/application.dart`
class CalMotionApp extends StatelessWidget {
  const CalMotionApp({
    super.key,
    required this.profile,
    required this.theme,
    required this.language,
    required this.config,
  });

  final ProfileModel profile;
  final ThemeModel theme;
  final LanguageModel language;
  final ConfigModel config;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<ProfileModel>.value(value: profile),
        ChangeNotifierProvider<ThemeModel>.value(value: theme),
        ChangeNotifierProvider<LanguageModel>.value(value: language),
        ChangeNotifierProvider<ConfigModel>.value(value: config),
        // HotModel 跟随档案变化：身高/体重/目标/热量预算改动后，
        // 首页热量环与三宏目标立即重算，无需重启 App
        ChangeNotifierProxyProvider<ProfileModel, HotModel>(
          create: (_) => HotModel(),
          update: (_, ProfileModel p, HotModel? model) {
            final HotModel m = model ?? HotModel();
            m.bindProfile(p.profile);
            return m;
          },
        ),
      ],
      child: Consumer2<ThemeModel, LanguageModel>(
        builder: (BuildContext context, ThemeModel t, LanguageModel l, _) {
          return MaterialApp(
            title: Constant.appName,
            debugShowCheckedModeBanner: false,
            theme: t.light,
            darkTheme: t.dark,
            themeMode: t.mode,
            locale: l.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            scrollBehavior: const _AppScrollBehavior(),
            home: const SplashPage(),
            builder: (BuildContext context, Widget? child) {
              final MediaQueryData mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: mq.textScaler.clamp(
                    minScaleFactor: 0.9,
                    maxScaleFactor: 1.2,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}

/// 允许全平台回弹滚动的滚动行为
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return child;
    }
    return super.buildOverscrollIndicator(context, child, details);
  }
}

/// 全局错误上报钩子（纯本地，仅控制台输出）
void installErrorHandler() {
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('uncaught: $error');
    return true;
  };
}
