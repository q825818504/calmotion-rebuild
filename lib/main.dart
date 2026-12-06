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
import 'network/http_manager.dart';
import 'network/interceptors/response_interceptor.dart';
import 'pages/page_splash.dart';
import 'small_widget/record_widget_channel.dart';
import 'view_model/config_model.dart';
import 'view_model/hot_model.dart';
import 'view_model/language_model.dart';
import 'view_model/theme_model.dart';
import 'view_model/user_model.dart';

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

  final SharedPreferences prefs = await SharedPreferences.getInstance();

  final UserModel user = UserModel(prefs);
  await user.restore();

  final ThemeModel theme =
      ThemeModel.fromCode(prefs.getInt(Constant.kThemeMode) ?? 0);
  final LanguageModel language =
      LanguageModel.fromCode(prefs.getInt(Constant.kLocale) ?? 0);
  final ConfigModel config = ConfigModel(prefs);

  HttpManager.I.setToken(user.token);
  HttpManager.I.locale = language.locale.languageCode;
  ResponseInterceptor.onTokenExpired = user.onTokenExpired;

  // 桌面小组件通道（对应原工程 small_widget/record_widget_channel.dart）
  RecordWidgetChannel.init();

  runApp(CalMotionApp(
    prefs: prefs,
    user: user,
    theme: theme,
    language: language,
    config: config,
  ));
}

/// 应用根 — 对应原工程 `lib/application.dart`
class CalMotionApp extends StatelessWidget {
  const CalMotionApp({
    super.key,
    required this.prefs,
    required this.user,
    required this.theme,
    required this.language,
    required this.config,
  });

  final SharedPreferences prefs;
  final UserModel user;
  final ThemeModel theme;
  final LanguageModel language;
  final ConfigModel config;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<UserModel>.value(value: user),
        ChangeNotifierProvider<ThemeModel>.value(value: theme),
        ChangeNotifierProvider<LanguageModel>.value(value: language),
        ChangeNotifierProvider<ConfigModel>.value(value: config),
        ChangeNotifierProvider<HotModel>(create: (_) => HotModel()),
        Provider<SharedPreferences>.value(value: prefs),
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

/// 允许全平台回弹滚动的滚动行为（iOS 手感）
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

/// 全局错误上报钩子（原工程接 flutter_bugly）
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
