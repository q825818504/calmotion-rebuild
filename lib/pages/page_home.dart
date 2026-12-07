import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constant/app_colors.dart';
import '../constant/text_style.dart';
import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_zh.dart';
import '../small_widget/record_widget_channel.dart';
import '../view_model/hot_model.dart';
import 'abrosia/frag_fasting.dart';
import 'ai/AITab.dart';
import 'food/page_food_list.dart';
import 'hot/frag_hot.dart';
import 'hot/report/page_report.dart';
import 'me/frag_me.dart';
import 'recipe/FragRecipe.dart';
import '../update/update_checker.dart';
import '../update/update_dialog.dart';
import '../local/local_store.dart';
import 'me/page_about.dart';

/// 主容器 — 对应原工程 `lib/pages/page_home.dart`。
///
/// 结构：`IndexedStack` + 底部自绘导航（`widget/float_nav_bar.dart`）。
/// 五个一级页面路径（来自 libapp.so 的 library 表）：
/// - `pages/hot/frag_hot.dart`
/// - `pages/recipe/FragRecipe.dart`
/// - `pages/ai/AITab.dart`
/// - `pages/abrosia/frag_fasting.dart`
/// - `pages/me/frag_me.dart`
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _index = widget.initialIndex;
  DateTime? _lastBack;

  StreamSubscription<String>? _routeSub;

  /// 桌面小组件点击 -> 页签
  static const Map<String, int> _widgetRoutes = <String, int>{
    'home': 0,
    'add_calorie': 0,
    'add_water': 0,
    'hotmap': 0,
    'recipe': 1,
    'ai': 2,
    'fasting': 3,
    'me': 4,
  };

  @override
  void initState() {
    super.initState();
    _checkUpdateOnce();
    // 小组件点击路由（对应 small_widget/record_widget_channel.dart）
    _routeSub = RecordWidgetChannel.routes.listen(_handleRoute);
    RecordWidgetChannel.consumeInitialRoute().then((String? r) {
      if (r != null && mounted) _handleRoute(r);
    });
  }

  /// 启动时静默检查一次更新（延迟 3 秒，不抢首帧）
  Future<void> _checkUpdateOnce() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final UpdateResult? r = await UpdateDialog.checkSilently();
    if (r == null || !mounted) return;
    // 同一版本只提示一次
    final UpdateResult? last = UpdateChecker.lastResult();
    if (last != null) {
      final int now = DateTime.now().millisecondsSinceEpoch;
      if (now - last.checkedAt < 0) return;
    }
    final String seenKey = 'seen.${r.info?.tagName ?? ""}';
    if (LocalStore.I.readMap('update', 'seen').containsKey(seenKey)) return;
    await LocalStore.I.writeMap(
        'update', <String, dynamic>{seenKey: 1}, 'seen');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('发现新版本 ${r.info?.tagName ?? ""}，可在「我的 → 关于 → 更多」查看'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: '查看',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AboutPage(initialTab: 2),
              ),
            );
          },
        ),
      ));
  }

  void _handleRoute(String route) {
    final int? target = _widgetRoutes[route];
    if (target == null || !mounted) return;
    setState(() => _index = target);
    // 切完页签再执行二次动作（打开弹窗 / 记一笔水 / 打开报告）
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterRoute(route));
  }

  /// 小组件点击的"直达"行为
  ///
  /// 桌面小组件存在的意义就是少点两下，所以不能只切页签：
  /// - `add_calorie` → 直接打开食物列表（按当前时段预选餐次）
  /// - `add_water`   → 直接记 250ml
  /// - `hotmap`      → 直接打开数据报告
  Future<void> _afterRoute(String route) async {
    if (!mounted) return;
    switch (route) {
      case 'add_calorie':
        final DateTime now = DateTime.now();
        final int period = now.hour < 10
            ? 1
            : now.hour < 14
                ? 2
                : now.hour < 20
                    ? 3
                    : 4;
        final bool? changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => FoodListPage(period: period),
          ),
        );
        if (changed == true && mounted) {
          await context.read<HotModel>().load(silent: true);
        }
      case 'add_water':
        await context.read<HotModel>().addWater(250);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            content: Text('已记录 250ml 饮水'),
            duration: Duration(seconds: 2),
          ));
      case 'hotmap':
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const ReportPage()),
        );
      default:
        break;
    }
  }

  @override
  void dispose() {
    _routeSub?.cancel();
    super.dispose();
  }

  static const List<_TabSpec> _tabs = <_TabSpec>[
    _TabSpec('tabHome', Icons.spa_outlined, Icons.spa),
    _TabSpec(
        'tabRecipe', Icons.restaurant_menu_outlined, Icons.restaurant_menu),
    _TabSpec('tabAi', Icons.auto_awesome_outlined, Icons.auto_awesome),
    _TabSpec('tabFasting', Icons.timelapse_outlined, Icons.timelapse),
    _TabSpec('tabMe', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<String> labels = <String>[
      l.tabHome,
      l.tabRecipe,
      l.tabAi,
      l.tabFasting,
      l.tabMe,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) return;
        if (_index != 0) {
          setState(() => _index = 0);
          return;
        }
        final DateTime now = DateTime.now();
        if (_lastBack == null ||
            now.difference(_lastBack!) > const Duration(seconds: 2)) {
          _lastBack = now;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(
              content: Text('再按一次退出食卡卡'),
              duration: Duration(seconds: 2),
            ));
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _index,
          children: const <Widget>[
            HotFragment(),
            RecipeFragment(),
            AiTabPage(),
            FastingFragment(),
            MeFragment(),
          ],
        ),
        bottomNavigationBar: _BottomNavBar(
          index: _index,
          labels: labels,
          tabs: _tabs,
          onTap: (int i) {
            if (i == _index) return;
            HapticFeedback.selectionClick();
            setState(() => _index = i);
          },
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.labelKey, this.icon, this.activeIcon);

  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
}

/// 底部导航：中间 AI 按钮抬起（对应 `widget/tab_icon.dart` + `float_nav_bar.dart`）
class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.index,
    required this.labels,
    required this.tabs,
    required this.onTap,
  });

  final int index;
  final List<String> labels;
  final List<_TabSpec> tabs;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottom > 0 ? bottom : 8, top: 6),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (int i) {
          final bool active = i == index;
          final bool isAi = i == 2;
          final _TabSpec spec = tabs[i];

          if (isAi) {
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Transform.translate(
                      offset: const Offset(0, -8),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              AppColors.primaryLight,
                              AppColors.primary,
                            ],
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border:
                              Border.all(color: AppColors.surface, width: 2.5),
                        ),
                        child: Icon(
                          spec.activeIcon,
                          size: 24,
                          color: active
                              ? AppColors.textOnPrimary
                              : AppColors.surface,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(0, -6),
                      child: Text(
                        labels[i],
                        style: AppTextStyle.tab.copyWith(
                          color:
                              active ? AppColors.primary : AppColors.textHint,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    active ? spec.activeIcon : spec.icon,
                    size: 23,
                    color: active ? AppColors.primary : AppColors.textHint,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    labels[i],
                    style: AppTextStyle.tab.copyWith(
                      color: active ? AppColors.primary : AppColors.textHint,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// 语言快捷访问（部分页面不需要 BuildContext 时使用）
const AppLocalizations zhFallback = AppLocalizationsZh(Locale('zh'));
