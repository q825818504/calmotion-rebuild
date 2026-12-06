import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';
import '../view_model/user_model.dart';
import 'me/page_phone_login.dart';
import 'page_home.dart';

/// 启动页 — 对应原工程 `lib/pages/page_loading.dart` + `utils/fuck_splash.dart`。
///
/// 视觉：`images/3.0x/fitness_logo_round.png`（绿色叉子 + 叶片）
/// 背景：`images/3.0x/jk_login_bg.png`（深色米调）
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), _go);
  }

  void _go() {
    if (!mounted) return;
    final UserModel user = context.read<UserModel>();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, __, ___) =>
            user.isLogin ? const HomePage() : const PhoneLoginPage(),
        transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // 顶部渐变装饰
          Positioned(
            top: -120,
            left: -60,
            right: -60,
            child: Container(
              height: 380,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.primaryWash,
                    AppColors.surface.withValues(alpha: 0),
                  ],
                  radius: 0.85,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _ctrl,
                    curve: Curves.easeOutBack,
                  ),
                  child: Image.asset(
                    'assets/images/3.0x/fitness_logo_round.png',
                    width: 96,
                    height: 96,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const SizedBox(height: 18),
                FadeTransition(
                  opacity: _ctrl,
                  child: Column(
                    children: <Widget>[
                      Text('食卡卡', style: AppTextStyle.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        '记录饮食 · 管理身体 · 科学减脂',
                        style: AppTextStyle.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Column(
              children: <Widget>[
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text('CalMotion 4.0.2', style: AppTextStyle.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
