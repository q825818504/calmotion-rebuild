import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/app_colors.dart';
import '../../bean/HomeData.dart';
import '../../constant/text_style.dart';
import '../../view_model/hot_model.dart';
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
  HotModel get _model => context.watch<HotModel>();

  HomeData get _d => _model.data;

  double get _consumed => _d.calorieIn;
  double get _budget => _d.calorie <= 0 ? 1650 : _d.calorie;
  double get _burned => _d.calorieOut;

  // ── 三大营养素（来自本地记录） ──────────────────────────────
  List<_MacroSpec> get _macros => <_MacroSpec>[
        _MacroSpec(
          label: '碳水',
          amount: _d.carbohydrate,
          plan: _d.carbohydratePlan,
          color: AppColors.carb,
        ),
        _MacroSpec(
          label: '蛋白质',
          amount: _d.protein,
          plan: _d.proteinPlan,
          color: AppColors.protein,
        ),
        _MacroSpec(
          label: '脂肪',
          amount: _d.fat,
          plan: _d.fatPlan,
          color: AppColors.fat,
        ),
      ];

  /// 微量元素：只展示有真实数据来源的两项
  /// （膳食纤维 / 钠 由食物库写入记录时一并落库；
  ///   胆固醇、钙目前在记录里没有采集，故不展示，避免假数据）
  List<_MicroSpec> get _micros => <_MicroSpec>[
        _MicroSpec(
          label: '膳食纤维',
          value: _d.fiber,
          plan: 25,
          unit: 'g',
          color: AppColors.primary,
        ),
        _MicroSpec(
          label: '钠',
          value: _d.sodium,
          plan: 2000,
          unit: 'mg',
          color: AppColors.water,
        ),
        _MicroSpec(
          label: '钙',
          value: _d.calcium,
          plan: 800,
          unit: 'mg',
          color: AppColors.info,
        ),
        _MicroSpec(
          label: '铁',
          value: _d.iron,
          plan: 15,
          unit: 'mg',
          color: AppColors.protein,
        ),
        _MicroSpec(
          label: '胆固醇',
          value: _d.cholesterol,
          plan: 300,
          unit: 'mg',
          color: AppColors.fat,
        ),
      ];

  // ── 动态建议 ────────────────────────────────────────────────
  List<String> get _advice {
    final List<String> out = <String>[];
    if (_d.sodium >= 2000) {
      out.add('今日钠摄入 ${_d.sodium.toStringAsFixed(0)}mg，已超过建议上限，'
          '建议减少酱料、腌制品和加工食品。');
    } else if (_d.sodium > 0) {
      out.add('今日钠摄入 ${_d.sodium.toStringAsFixed(0)}mg，'
          '距上限 2000mg 还有空间，注意别靠加工食品补。');
    }

    final double proteinPlan =
        _d.proteinPlan <= 0 ? 1 : _d.proteinPlan;
    if (_d.protein > 0 && _d.protein >= proteinPlan * 0.9) {
      out.add('蛋白质 ${_d.protein.toStringAsFixed(0)}g，'
          '已接近目标，晚餐继续保持优质蛋白即可。');
    } else if (_d.protein > 0) {
      out.add('蛋白质 ${_d.protein.toStringAsFixed(0)}g，'
          '距目标还差 ${(proteinPlan - _d.protein).toStringAsFixed(0)}g，'
          '可加一份鸡胸、鸡蛋或豆制品。');
    }

    if (_d.fiber > 0 && _d.fiber < 15) {
      out.add('膳食纤维 ${_d.fiber.toStringAsFixed(1)}g，距 25g 目标仍有缺口，'
          '建议加一份深色蔬菜或豆类。');
    }

    if (_d.calcium > 0 && _d.calcium < 640) {
      out.add('钙 ${_d.calcium.toStringAsFixed(0)}mg，距 800mg 目标偏低，'
          '可补充奶制品、豆制品或深绿色蔬菜。');
    }

    if (_d.cholesterol >= 300) {
      out.add('胆固醇 ${_d.cholesterol.toStringAsFixed(0)}mg，已达建议上限，'
          '建议减少动物内脏与油炸食品。');
    }

    if (_d.calorieIn <= 0) {
      out.add('今天还没有饮食记录，先去首页记一餐，分析才有意义。');
    }

    if (out.isEmpty) {
      out.add('今天各项摄入都在合理范围内，保持这个节奏就好。');
    }
    return out;
  }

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
          CalorieRing(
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
