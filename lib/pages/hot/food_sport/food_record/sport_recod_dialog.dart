import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../bean/Profile.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/text_style.dart';
import '../../../../view_model/hot_model.dart';
import '../../../../view_model/profile_model.dart';
import '../../../../widget/app_card.dart';
import '../../../../local/local_repository.dart';
import '../../../../bean/sport.dart';

/// 运动记录弹窗 —— 对应原工程
/// `lib/pages/hot/food_sport/food_record/sport_recod_dialog.dart`
/// （原工程把 `record` 拼作 `recod`，此处保留原拼写）。
///
/// 热量估算：`kcal = MET × 体重(kg) × 小时`
/// MET 值取自《体力活动纲要》(Compendium of Physical Activities) 常用值。
Future<void> showSportRecordDialog(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext c) => const _SportSheet(),
  );
}

/// 一条运动定义
class SportDef {
  const SportDef(this.name, this.met, this.icon,
      {this.id = 0, this.custom = false});

  final String name;

  /// 代谢当量
  final double met;
  final IconData icon;

  /// 自定义运动的 id（内置为 0）
  final int id;
  final bool custom;

  /// 由 `Sport` 转换（自定义运动里 `calorie` 存的是 MET）
  factory SportDef.fromSport(Sport s) => SportDef(
        s.sportName,
        s.calorie > 0 ? s.calorie : 5.0,
        _iconFor(s.sportLabels),
        id: s.sportId,
        custom: true,
      );

  static IconData _iconFor(String label) {
    switch (label) {
      case '有氧':
        return Icons.directions_run;
      case '力量':
        return Icons.fitness_center;
      case '柔韧':
        return Icons.self_improvement;
      default:
        return Icons.sports_gymnastics;
    }
  }
}

/// 内置 + 自定义（自定义排前面，方便找自己建的）
List<SportDef> allSports() => <SportDef>[
      ...LocalRepository.I.customSports().map(SportDef.fromSport),
      ...kSports,
    ];

const List<SportDef> kSports = <SportDef>[
  SportDef('走路', 3.5, Icons.directions_walk),
  SportDef('快走', 4.3, Icons.directions_walk),
  SportDef('慢跑', 7.0, Icons.directions_run),
  SportDef('跑步 8km/h', 8.3, Icons.directions_run),
  SportDef('骑行', 6.8, Icons.directions_bike),
  SportDef('游泳', 6.0, Icons.pool),
  SportDef('跳绳', 11.0, Icons.cable),
  SportDef('力量训练', 5.0, Icons.fitness_center),
  SportDef('瑜伽', 2.5, Icons.self_improvement),
  SportDef('健身操', 6.5, Icons.sports_gymnastics),
  SportDef('爬楼梯', 8.8, Icons.stairs),
  SportDef('椭圆机', 5.0, Icons.settings_input_component),
  SportDef('划船机', 7.0, Icons.rowing),
  SportDef('徒步', 6.0, Icons.hiking),
  SportDef('篮球', 6.5, Icons.sports_basketball),
  SportDef('足球', 7.0, Icons.sports_soccer),
  SportDef('羽毛球', 5.5, Icons.sports_tennis),
  SportDef('乒乓球', 4.0, Icons.sports_tennis),
  SportDef('舞蹈', 5.0, Icons.music_note),
  SportDef('拉伸', 2.3, Icons.accessibility_new),
];

class _SportSheet extends StatefulWidget {
  const _SportSheet();

  @override
  State<_SportSheet> createState() => _SportSheetState();
}

class _SportSheetState extends State<_SportSheet> {
  late List<SportDef> _sports = allSports();
  late SportDef _selected = _sports.first;
  int _minutes = 30;
  bool _saving = false;

  double _kcal(double weightKg) => _selected.met * weightKg * (_minutes / 60.0);

  Future<void> _submit(double weightKg) async {
    if (_saving) return;
    setState(() => _saving = true);
    final HotModel model = context.read<HotModel>();
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    await model.addSportRecord(
      sportId: _selected.custom
          ? _selected.id
          : kSports.indexWhere((SportDef d) => d.name == _selected.name) + 1,
      sportName: _selected.name,
      minutes: _minutes,
      calorie: double.parse(_kcal(weightKg).toStringAsFixed(0)),
    );

    if (!mounted) return;
    nav.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
          '已记录：${_selected.name} $_minutes 分钟 · '
          '${_kcal(weightKg).toStringAsFixed(0)} kcal',
        ),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final Profile p = context.watch<ProfileModel>().profile;
    final double kg = p.weight <= 0 ? 65 : p.weight;
    final double kcal = _kcal(kg);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dividerDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Text('记录运动', style: AppTextStyle.titleMedium),
              const Spacer(),
              Text('体重 ${kg.toStringAsFixed(1)}kg',
                  style: AppTextStyle.caption),
            ],
          ),
          const SizedBox(height: 12),

          // 运动选择
          SizedBox(
            height: 168,
            child: GridView.builder(
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.95,
              ),
              itemCount: _sports.length,
              itemBuilder: (BuildContext c, int i) {
                final SportDef s = _sports[i];
                final bool active = s.name == _selected.name;
                return GestureDetector(
                  onTap: () => setState(() => _selected = s),
                  child: Container(
                    decoration: BoxDecoration(
                      color:
                          active ? AppColors.primaryWash : AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? AppColors.primary : AppColors.divider,
                        width: active ? 1.3 : 0.6,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          s.icon,
                          size: 20,
                          color: active
                              ? AppColors.primaryDeep
                              : AppColors.textHint,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 9.5,
                            color: active
                                ? AppColors.primaryDeep
                                : AppColors.textSecondary,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // 时长
          Row(
            children: <Widget>[
              Text('时长', style: AppTextStyle.label),
              const Spacer(),
              Text(
                '$_minutes 分钟',
                style: AppTextStyle.numberSmall.copyWith(
                  fontSize: 15,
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
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: _minutes.toDouble(),
              min: 5,
              max: 180,
              divisions: 35,
              onChanged: (double v) => setState(() => _minutes = v.round()),
            ),
          ),

          // 预估热量
          AppCard(
            color: AppColors.primaryWash,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: <Widget>[
                const Icon(Icons.local_fire_department,
                    size: 16, color: AppColors.primaryDeep),
                const SizedBox(width: 6),
                Text('预计消耗', style: AppTextStyle.caption),
                const Spacer(),
                Text(
                  kcal.toStringAsFixed(0),
                  style: AppTextStyle.numberSmall.copyWith(
                    fontSize: 18,
                    color: AppColors.primaryDeep,
                  ),
                ),
                const SizedBox(width: 2),
                Text('kcal', style: AppTextStyle.caption.copyWith(fontSize: 9)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '按 MET ${_selected.met} × 体重 ${kg.toStringAsFixed(1)}kg × '
            '${(_minutes / 60).toStringAsFixed(2)}h 估算，仅供参考。',
            style: AppTextStyle.caption.copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 14),
          GreenButton(
            text: '添加运动记录',
            loading: _saving,
            onTap: _saving ? null : () => _submit(kg),
          ),
        ],
      ),
    );
  }
}
