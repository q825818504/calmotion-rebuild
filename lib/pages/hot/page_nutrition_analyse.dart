import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../widget/app_card.dart';
import '../../widget/calorie_ring.dart';

/// 营养分析页 — 对应原工程 `lib/pages/hot/page_nutrition_analyse.dart`。
///
/// 入口：首页日期栏右侧「分析」（`frag_hot.dart` → `NutritionAnalysePage`）。
/// 数据：今日摄入 860 kcal / 预算 1650 kcal / 运动消耗 210 kcal。
class NutritionAnalysePage extends StatefulWidget {
  const NutritionAnalysePage({super.key});

  @override
  State<NutritionAnalysePage> createState() => _NutritionAnalysePageState();
}

class _NutritionAnalysePageState extends State<NutritionAnalysePage> {
  static const double _consumed = 860;
  static const double _budget = 1650;
  static const double _burned = 210;

  static const List<_MacroSpec> _macros = <_MacroSpec>[
    _MacroSpec(
      label: '碳水',
      amount: 96,
      plan: 231,
      color: AppColors.carb,
    ),
    _MacroSpec(
      label: '蛋白质',
      amount: 52,
      plan: 66,
      color: AppColors.protein,
    ),
    _MacroSpec(
      label: '脂肪',
      amount: 28,
      plan: 51,
      color: AppColors.fat,
    ),
  ];

  static const List<_MicroSpec> _micros = <_MicroSpec>[
    _MicroSpec(
      label: '膳食纤维',
      value: 12.4,
      plan: 25,
      unit: 'g',
      color: AppColors.primary,
    ),
    _MicroSpec(
      label: '钠',
      value: 1480,
      plan: 2000,
      unit: 'mg',
      color: AppColors.water,
    ),
    _MicroSpec(
      label: '胆固醇',
      value: 210,
      plan: 300,
      unit: 'mg',
      color: AppColors.fat,
    ),
    _MicroSpec(
      label: '钙',
      value: 480,
      plan: 800,
      unit: 'mg',
      color: AppColors.info,
    ),
  ];

  static const List<String> _advice = <String>[
    '每日建议摄入上限8.2~20mg，今日钠摄入超标，建议减少酱料、腌制品和加工食品。',
    '蛋白质摄入充足，建议晚餐继续保持优质蛋白来源。',
    '膳食纤维距目标仍有明显缺口，可在一日三餐中加入一份深色蔬菜或豆类。',
    '今日钙摄入偏低，建议补充奶制品、豆制品与深绿色蔬菜，必要时分次摄入。',
  ];

  double get _remaining => _budget + _burned - _consumed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('营养分析'),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        titleTextStyle: AppTextStyle.titleMedium,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: <Widget>[
          _buildCalorieCard(),
          const SizedBox(height: 12),
          _buildMacroCard(),
          const SizedBox(height: 12),
          _buildMicroCard(),
          const SizedBox(height: 12),
          _buildAdviceCard(),
          const SizedBox(height: 14),
          Text(
            '免责声明：营养标准和建议基于健康成年人一般膳食参考值，仅供健康管理参考，不作为医疗诊断或治疗依据。',
            textAlign: TextAlign.center,
            style: AppTextStyle.caption.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieCard() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('今日热量', style: AppTextStyle.titleSmall),
              const Spacer(),
              PillTag(
                text: '还可摄入 ${_remaining.toStringAsFixed(0)} kcal',
                color: AppColors.primary,
                icon: Icons.bolt_rounded,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const CalorieRing(
            consumed: _consumed,
            budget: _budget,
            burned: _burned,
            size: 180,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              _MetricText(label: '摄入', value: _consumed.toStringAsFixed(0)),
              _MetricText(label: '预算', value: _budget.toStringAsFixed(0)),
              _MetricText(label: '消耗', value: _burned.toStringAsFixed(0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroCard() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: '三大营养素',
            icon: Icons.pie_chart_outline_rounded,
            action: '目标占比 50/25/25',
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              for (final _MacroSpec spec in _macros)
                MacroRing(
                  value: spec.amount / spec.plan,
                  color: spec.color,
                  label: spec.label,
                  amount: spec.amount,
                  plan: spec.plan,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              for (final _MacroSpec spec in _macros)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        '${spec.amount.toStringAsFixed(0)} / ${spec.plan.toStringAsFixed(0)}g',
                        style: AppTextStyle.label.copyWith(
                          color: spec.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '完成 ${(spec.amount / spec.plan * 100).toStringAsFixed(0)}%',
                        style: AppTextStyle.caption,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMicroCard() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: '微量元素',
            icon: Icons.spa_outlined,
            action: '参考值',
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < _micros.length; i++) ...<Widget>[
            NutritionBar(
              label: _micros[i].label,
              value: _micros[i].value,
              plan: _micros[i].plan,
              color: _micros[i].color,
              unit: _micros[i].unit,
            ),
            if (i != _micros.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }

  Widget _buildAdviceCard() {
    return AppCard(
      color: AppColors.primaryWash,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.lightbulb_outline_rounded,
                size: 15,
                color: AppColors.primaryDeep,
              ),
              const SizedBox(width: 5),
              Text(
                '营养师建议',
                style: AppTextStyle.titleSmall.copyWith(
                  color: AppColors.primaryDeep,
                ),
              ),
              const Spacer(),
              Text('AI 生成', style: AppTextStyle.caption),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < _advice.length; i++) ...<Widget>[
            _AdviceRow(index: i + 1, text: _advice[i]),
            if (i != _advice.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

/// 顶部三个数字小结
class _MetricText extends StatelessWidget {
  const _MetricText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(value, style: AppTextStyle.numberSmall),
            const SizedBox(width: 2),
            Text('kcal', style: AppTextStyle.caption),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyle.caption),
      ],
    );
  }
}

/// 单条建议
class _AdviceRow extends StatelessWidget {
  const _AdviceRow({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.only(top: 2),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$index',
            style: AppTextStyle.caption.copyWith(
              fontSize: 9,
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.bodySmall.copyWith(
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// 三大营养素占位规格
class _MacroSpec {
  const _MacroSpec({
    required this.label,
    required this.amount,
    required this.plan,
    required this.color,
  });

  final String label;
  final double amount;
  final double plan;
  final Color color;
}

/// 微量元素规格
class _MicroSpec {
  const _MicroSpec({
    required this.label,
    required this.value,
    required this.plan,
    required this.unit,
    required this.color,
  });

  final String label;
  final double value;
  final double plan;
  final String unit;
  final Color color;
}
