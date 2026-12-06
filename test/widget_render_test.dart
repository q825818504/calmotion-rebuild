import 'package:calmotion/constant/app_colors.dart';
import 'package:calmotion/widget/app_card.dart';
import 'package:calmotion/widget/calorie_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget 层烟囱测试 —— 单元测试覆盖了数据层，这里补 UI 渲染。
///
/// 只断言「能画出来 + 关键文案存在」，不做像素级校验；
/// 目的是防止重构时把组件树改崩。
void main() {
  Widget host(Widget child, {Brightness brightness = Brightness.light}) {
    return MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('CalorieRing', () {
    testWidgets('显示剩余热量与预算', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const CalorieRing(consumed: 500, budget: 1650, burned: 100),
      ));
      await tester.pumpAndSettle();

      expect(find.text('还可摄入'), findsOneWidget);
      // 1650 + 100 - 500 = 1250
      expect(find.textContaining('1250', findRichText: true),
          findsOneWidget);
      expect(find.textContaining('预算 1650'), findsOneWidget);
    });

    testWidgets('超出预算时显示「超出」', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const CalorieRing(consumed: 2000, budget: 1650),
      ));
      await tester.pumpAndSettle();

      expect(find.text('超出'), findsOneWidget);
      expect(find.textContaining('350', findRichText: true),
          findsOneWidget);
    });

    testWidgets('深色主题下不抛异常', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const CalorieRing(consumed: 800, budget: 1500),
        brightness: Brightness.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('showCenterText=false 时只画环', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const CalorieRing(
          consumed: 800,
          budget: 1500,
          showCenterText: false,
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('还可摄入'), findsNothing);
    });
  });

  group('MacroRing / NutritionBar', () {
    testWidgets('MacroRing 显示数值与单位', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const MacroRing(
          value: 0.5,
          color: AppColors.carb,
          label: '碳水',
          amount: 96,
          plan: 231,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('碳水'), findsOneWidget);
      expect(find.text('96'), findsOneWidget);
    });

    testWidgets('NutritionBar 显示进度文本', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const SizedBox(
          width: 300,
          child: NutritionBar(
            label: '膳食纤维',
            value: 12.4,
            plan: 25,
            color: AppColors.primary,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('膳食纤维'), findsOneWidget);
      expect(find.textContaining('12.4 / 25'), findsOneWidget);
    });
  });

  group('AppCard 家族', () {
    testWidgets('AppCard 渲染子节点', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const AppCard(child: Text('卡片内容')),
      ));
      await tester.pumpAndSettle();
      expect(find.text('卡片内容'), findsOneWidget);
    });

    testWidgets('AppCard 可点击时响应 tap', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(host(
        AppCard(
          onTap: () => taps++,
          child: const Text('点我'),
        ),
      ));
      await tester.tap(find.text('点我'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('SectionTitle 有 action 时显示箭头', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const SizedBox(
          width: 320,
          child: SectionTitle(title: '标题', action: '查看全部'),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('标题'), findsOneWidget);
      expect(find.text('查看全部'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('GreenButton 禁用时不触发回调', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(host(
        SizedBox(
          width: 200,
          child: GreenButton(
            text: '保存',
            enable: false,
            onTap: () => taps++,
          ),
        ),
      ));
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(taps, 0);
    });

    testWidgets('EmptyView 显示占位文案', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const EmptyView(text: '暂无数据'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('暂无数据'), findsOneWidget);
    });

    testWidgets('PillTag 渲染文本', (WidgetTester tester) async {
      await tester.pumpWidget(host(
        const PillTag(text: '高蛋白'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('高蛋白'), findsOneWidget);
    });
  });
}
