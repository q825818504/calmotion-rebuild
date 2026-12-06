import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/Profile.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';
import '../page_home.dart';

/// 首次使用引导 —— 对应原工程 `lib/pages/guide/` 的九步引导。
///
/// 本地版压缩为三步（原版九步里 5 步是账号/付费相关，已剔除）：
/// 1. 欢迎与本地版说明
/// 2. 基本信息（性别 / 身高 / 体重 / 年龄）
/// 3. 目标（目标体重 + 减重节奏）→ 本地算推荐热量
class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final PageController _pager = PageController();
  int _index = 0;

  // 表单状态
  int _sex = 1;
  double _height = 170;
  double _weight = 65;
  double _target = 60;
  int _age = 28;

  /// 0 缓 / 1 标准 / 2 快
  int _speed = 1;

  static const List<String> _speedLabels = <String>['稳步', '标准', '加速'];
  static const List<double> _speedKcal = <double>[200, 350, 500];

  bool get _isLast => _index == 2;

  double get _recommend => Profile.recommendCalorie(
        weightKg: _weight,
        heightCm: _height,
        age: _age,
        sex: _sex,
        targetWeight: _target,
      );

  double get _bmi {
    final double m = _height / 100;
    return m <= 0 ? 0 : _weight / (m * m);
  }

  String get _bmiLevel {
    final double v = _bmi;
    if (v < 18.5) return '体重过低';
    if (v < 24) return '正常';
    if (v < 28) return '超重';
    return '肥胖';
  }

  Future<void> _finish() async {
    final ProfileModel model = context.read<ProfileModel>();
    await model.patch((Profile p) => p.copyWith(
          sex: _sex,
          height: _height,
          weight: _weight,
          targetWeight: _target,
          caloriePlan: _recommend,
          guideDone: true,
        ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const _GuideDonePage()),
    );
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _pager.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // 进度
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: List<Widget>.generate(3, (int i) {
                  final bool active = i <= _index;
                  return Expanded(
                    child: Container(
                      height: 3.5,
                      margin: EdgeInsets.only(right: i == 2 ? 0 : 6),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pager,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (int i) => setState(() => _index = i),
                children: <Widget>[
                  _welcome(),
                  _basic(),
                  _goal(),
                ],
              ),
            ),
            // 底部按钮
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: <Widget>[
                  if (_index > 0)
                    TextButton(
                      onPressed: () => _pager.previousPage(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                      ),
                      child: const Text('上一步'),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: 140,
                    child: GreenButton(
                      text: _isLast ? '开始使用' : '下一步',
                      onTap: _next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 第 1 屏 ─────────────────────────────────────────────────

  Widget _welcome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
      child: Column(
        children: <Widget>[
          Image.asset(
            'assets/images/3.0x/fitness_logo_round.png',
            width: 96,
            height: 96,
          ),
          const SizedBox(height: 20),
          Text('欢迎使用食卡卡', style: AppTextStyle.titleLarge),
          const SizedBox(height: 8),
          Text(
            '记录饮食热量 · 管理身体变化',
            style: AppTextStyle.caption,
          ),
          const SizedBox(height: 28),
          AppCard(
            color: AppColors.primaryWash,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _bullet('无需注册登录，打开即用'),
                _bullet('无会员、无付费、无次数限制'),
                _bullet('所有数据只保存在本机，不上传'),
                _bullet('内置 154 条常见食物，可离线记录'),
                _bullet('桌面小组件实时查看热量与断食'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '下面花 30 秒填一下身体数据，我们就能算出适合你的每日热量预算。',
            textAlign: TextAlign.center,
            style: AppTextStyle.caption.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.check_circle,
                  size: 14, color: AppColors.primaryDeep),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: AppTextStyle.bodySmall.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      );

  // ── 第 2 屏 ─────────────────────────────────────────────────

  Widget _basic() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('基本信息', style: AppTextStyle.titleLarge),
          const SizedBox(height: 6),
          Text('用于计算基础代谢与 BMI，仅存本机。', style: AppTextStyle.caption),
          const SizedBox(height: 24),

          // 性别
          Text('性别', style: AppTextStyle.label),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              for (final (int v, String t, IconData ic) in <(int, String, IconData)>[
                (1, '男', Icons.male),
                (2, '女', Icons.female),
              ])
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _sex = v),
                    child: Container(
                      height: 52,
                      margin: EdgeInsets.only(right: v == 1 ? 10 : 0),
                      decoration: BoxDecoration(
                        color: _sex == v
                            ? AppColors.primaryWash
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _sex == v
                              ? AppColors.primary
                              : AppColors.divider,
                          width: _sex == v ? 1.4 : 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(ic,
                              size: 18,
                              color: _sex == v
                                  ? AppColors.primaryDeep
                                  : AppColors.textHint),
                          const SizedBox(width: 6),
                          Text(
                            t,
                            style: AppTextStyle.bodyMedium.copyWith(
                              fontWeight: _sex == v
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: _sex == v
                                  ? AppColors.primaryDeep
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          _SliderField(
            label: '身高',
            value: _height,
            min: 130,
            max: 210,
            unit: 'cm',
            decimals: 0,
            onChanged: (double v) => setState(() => _height = v),
          ),
          const SizedBox(height: 14),
          _SliderField(
            label: '体重',
            value: _weight,
            min: 35,
            max: 150,
            unit: 'kg',
            decimals: 1,
            onChanged: (double v) => setState(() => _weight = v),
          ),
          const SizedBox(height: 14),
          _SliderField(
            label: '年龄',
            value: _age.toDouble(),
            min: 12,
            max: 90,
            unit: '岁',
            decimals: 0,
            onChanged: (double v) => setState(() => _age = v.round()),
          ),
          const SizedBox(height: 20),
          AppCard(
            color: AppColors.primaryWash,
            child: Row(
              children: <Widget>[
                const Icon(Icons.info_outline,
                    size: 15, color: AppColors.primaryDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '你的 BMI ${_bmi.toStringAsFixed(1)}（$_bmiLevel）',
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.primaryDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 第 3 屏 ─────────────────────────────────────────────────

  Widget _goal() {
    final double delta = _weight - _target;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('你的目标', style: AppTextStyle.titleLarge),
          const SizedBox(height: 6),
          Text('目标体重决定每日热量缺口。', style: AppTextStyle.caption),
          const SizedBox(height: 24),
          _SliderField(
            label: '目标体重',
            value: _target,
            min: 35,
            max: 150,
            unit: 'kg',
            decimals: 1,
            onChanged: (double v) => setState(() => _target = v),
          ),
          const SizedBox(height: 20),
          Text('减重节奏', style: AppTextStyle.label),
          const SizedBox(height: 8),
          Row(
            children: List<Widget>.generate(3, (int i) {
              final bool active = i == _speed;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _speed = i),
                  child: Container(
                    height: 48,
                    margin: EdgeInsets.only(right: i == 2 ? 0 : 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active
                            ? AppColors.primary
                            : AppColors.divider,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          _speedLabels[i],
                          style: AppTextStyle.label.copyWith(
                            color:
                                active ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '约 ${_speedKcal[i].toStringAsFixed(0)} kcal/天缺口',
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 8.5,
                            color: active
                                ? Colors.white70
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          // 结果预览
          AppCard(
            child: Column(
              children: <Widget>[
                Text('每日推荐摄入', style: AppTextStyle.caption),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: _recommend.toStringAsFixed(0),
                        style: AppTextStyle.numberHuge.copyWith(
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      TextSpan(
                        text: ' kcal',
                        style: AppTextStyle.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  delta.abs() < 0.5
                      ? '当前为保持体重模式'
                      : (delta > 0
                          ? '目标减重 ${delta.toStringAsFixed(1)} kg'
                          : '目标增重 ${(-delta).toStringAsFixed(1)} kg'),
                  style: AppTextStyle.caption.copyWith(
                    color: AppColors.primaryDeep,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '免责声明：推荐值基于 Mifflin-St Jeor 公式与通用活动系数估算，'
            '仅供参考，不作为医疗诊断或治疗依据。如有特殊健康状况请咨询专业医师或营养师。',
            style: AppTextStyle.caption.copyWith(fontSize: 10, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _SliderField extends StatelessWidget {
  const _SliderField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.decimals,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final int decimals;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(label, style: AppTextStyle.label),
            const Spacer(),
            Text(
              '${value.toStringAsFixed(decimals)} $unit',
              style: AppTextStyle.numberSmall.copyWith(
                fontSize: 16,
                color: AppColors.primaryDeep,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.primaryWash,
            thumbColor: AppColors.primary,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: ((max - min) * (decimals == 0 ? 1 : 10)).round(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// 引导完成页 —— 短暂停留后进入首页
class _GuideDonePage extends StatefulWidget {
  const _GuideDonePage();

  @override
  State<_GuideDonePage> createState() => _GuideDonePageState();
}

class _GuideDonePageState extends State<_GuideDonePage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primaryWash,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  size: 40, color: AppColors.primaryDeep),
            ),
            const SizedBox(height: 18),
            Text('设置完成', style: AppTextStyle.titleLarge),
            const SizedBox(height: 6),
            Text('开始记录你的第一餐吧', style: AppTextStyle.caption),
          ],
        ),
      ),
    );
  }
}
