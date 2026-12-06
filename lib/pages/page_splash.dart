import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';
import '../view_model/profile_model.dart';
import 'guide/page_guide.dart';
import 'page_home.dart';

/// 启动页 —— 本地无限制版：**不再分流到登录页**，直接进入主容器。
///
/// 原实现会判断 `user.isLogin` 决定去首页还是登录页；
/// 本地版没有账号体系，因此只保留品牌动效 + 首帧预热。
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1100), _go);
  }

  void _go() {
    if (!mounted) return;
    // 首次使用（未完成引导）先进体检录入，否则直达首页
    final bool guided = context.read<ProfileModel>().profile.guideDone;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) =>
            guided ? const HomePage() : const GuidePage(),
        transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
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
                        '记录饮食 · 管理身体 · 本地无限制',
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
                Text('本地版 · 数据仅存于本机', style: AppTextStyle.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
