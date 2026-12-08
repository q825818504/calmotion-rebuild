import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/Profile.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../view_model/theme_model.dart';
import '../../widget/app_card.dart';
import '../body/page_body_data.dart';
import '../food/page_ai_food_photo.dart';
import '../food/page_food_custom_manager.dart';
import '../body/page_target_plan.dart';
import '../recipe/page_my_recipe.dart';
import '../scale/page_scale.dart';
import '../share/page_share.dart';
import 'page_about.dart';
import '../hot/note/page_note_list.dart';
import '../sport/page_sport_custom_manager.dart';
import '../food/page_food_list.dart';
import 'page_backup.dart';
import 'page_region_language_setting.dart';
import 'page_unit_setting.dart';
import 'page_ai_provider.dart';
import 'page_badges.dart';
import 'page_hot_map.dart';

/// 我的 —— 本地无限制版。
///
/// 与复刻自原应用的第一版相比，**去掉**了：
/// 登录/退出登录、VIP 卡片、积分商城、邀请好友、手机号、AI 电量。
/// 保留并强化本地能力：档案编辑、连续记录、BMI、主题、单位、地区语言、清除数据。
class MeFragment extends StatefulWidget {
  const MeFragment({super.key});

  @override
  State<MeFragment> createState() => _MeFragmentState();
}

class _MeFragmentState extends State<MeFragment>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final LocalRepository _repo = LocalRepository.I;

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// 资料编辑：昵称 / 性别 / 身高 / 体重 / 目标体重
  Future<void> _editProfile() async {
    final ProfileModel model = context.read<ProfileModel>();
    final Profile p = model.profile;
    final TextEditingController name = TextEditingController(text: p.name);
    final TextEditingController height =
        TextEditingController(text: p.height.toStringAsFixed(0));
    final TextEditingController weight =
        TextEditingController(text: p.weight.toStringAsFixed(1));
    final TextEditingController target =
        TextEditingController(text: p.targetWeight.toStringAsFixed(1));
    int sex = p.sex;

    final bool? ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => StatefulBuilder(
        builder: (BuildContext c, StateSetter setLocal) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(c).viewInsets.bottom + 18,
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
              Text('编辑资料', style: AppTextStyle.titleMedium),
              const SizedBox(height: 14),
              _Field(label: '昵称', controller: name, hint: '给自己起个名字'),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Text('性别', style: AppTextStyle.label),
                  const SizedBox(width: 14),
                  for (final (int v, String t) in <(int, String)>[
                    (1, '男'),
                    (2, '女'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setLocal(() => sex = v),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: sex == v
                                ? AppColors.primary
                                : AppColors.primaryWash,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            t,
                            style: AppTextStyle.label.copyWith(
                              color: sex == v
                                  ? Colors.white
                                  : AppColors.primaryDeep,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _Field(
                label: '身高',
                controller: height,
                hint: 'cm',
                keyboardType: TextInputType.number,
                suffix: 'cm',
              ),
              const SizedBox(height: 10),
              _Field(
                label: '体重',
                controller: weight,
                hint: 'kg',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                suffix: 'kg',
              ),
              const SizedBox(height: 10),
              _Field(
                label: '目标体重',
                controller: target,
                hint: 'kg',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                suffix: 'kg',
              ),
              const SizedBox(height: 18),
              GreenButton(
                text: '保存',
                onTap: () => Navigator.of(c).pop(true),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok != true) return;
    final double h = double.tryParse(height.text.trim()) ?? p.height;
    final double w = double.tryParse(weight.text.trim()) ?? p.weight;
    final double t = double.tryParse(target.text.trim()) ?? p.targetWeight;
    await model.patch((Profile cur) => cur.copyWith(
          name: name.text.trim().isEmpty ? cur.name : name.text.trim(),
          sex: sex,
          height: h.clamp(80, 250).toDouble(),
          weight: w.clamp(25, 300).toDouble(),
          targetWeight: t.clamp(25, 300).toDouble(),
        ));
    if (!mounted) return;
    _toast('资料已保存');
    setState(() {});
  }

  Future<void> _pickTheme() async {
    final ThemeModel t = context.read<ThemeModel>();
    final ThemeMode? picked = await showModalBottomSheet<ThemeMode>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (BuildContext c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text('外观', style: AppTextStyle.titleSmall),
            ),
            const Divider(height: 1),
            for (final ThemeMode m in ThemeModel.supported)
              ListTile(
                dense: true,
                title:
                    Text(ThemeModel.labelOf(m), style: AppTextStyle.bodyMedium),
                trailing: t.mode == m
                    ? const Icon(Icons.check,
                        size: 16, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(c).pop(m),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    t.setMode(picked);
    if (!mounted) return;
    _toast('已切换为${ThemeModel.labelOf(picked)}');
  }

  Future<void> _wipe() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('清除全部本地数据'),
        content: const Text(
          '这会删除本机上的饮食记录、断食记录、体重记录与个人档案，'
          '且无法恢复。确认继续吗？',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('清除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<ProfileModel>().reset();
    if (!mounted) return;
    _toast('已清除全部本地数据');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final ProfileModel model = context.watch<ProfileModel>();
    final ThemeModel theme = context.watch<ThemeModel>();
    final Profile p = model.profile;
    final int streak = _repo.streakDays();
    final int totalDays = _repo.recordedDates().length;

    final List<(String, String)> entries = <(String, String)>[
      ('assets/images/3.0x/me_profile.png', '身体数据'),
      ('assets/images/3.0x/me_plan.png', '体脂秤'),
      ('assets/images/3.0x/me_plan.png', '目标与计划'),
      ('assets/images/3.0x/me_custom_food.png', '我的食谱'),
      ('assets/images/3.0x/me_collected.png', '收藏'),
      ('assets/images/3.0x/ai_photo.svg', 'AI 拍照识食'),
      ('assets/images/3.0x/me_custom_food.png', '自定义食物'),
      ('assets/images/3.0x/me_custom_sport.png', '自定义运动'),
      ('assets/images/3.0x/me_ai_sport.png', 'AI 供应商'),
      ('assets/images/3.0x/me_target.png', l.unitSetting),
      ('assets/images/3.0x/icon_goals.png', l.regionLanguage),
      ('assets/images/3.0x/icon_share.png', '分享卡片'),
      ('assets/images/3.0x/bxs_hot.png', '记录热力图'),
      ('assets/images/3.0x/trophy.png', '徽章'),
      ('assets/images/3.0x/me_ai_sport.png', '外观'),
      ('assets/images/3.0x/me_diary.png', '饮食日记'),
      ('assets/images/3.0x/me_target.png', '数据导出'),
      ('assets/images/3.0x/me_custom_sport.png', '清除数据'),
      ('assets/images/3.0x/trophy.png', '关于'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 26),
        children: <Widget>[
          _ProfileCard(profile: p, onEdit: _editProfile),
          const SizedBox(height: 12),
          _StatCard(streak: streak, totalDays: totalDays, profile: p),
          const SizedBox(height: 12),
          // 本地版说明：替代原版 VIP / 积分卡
          AppCard(
            color: AppColors.primaryWash,
            child: Row(
              children: <Widget>[
                const Icon(Icons.verified_user_outlined,
                    size: 18, color: AppColors.primaryDeep),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '本地无限制版',
                        style: AppTextStyle.titleSmall.copyWith(
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '无需登录、无会员、无付费。全部功能直接可用，'
                        '所有数据只保存在本机，卸载即清除。',
                        style: AppTextStyle.caption.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: SectionTitle(
                    title: '我的服务',
                    icon: Icons.grid_view_rounded,
                  ),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: entries.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 4,
                    childAspectRatio: 0.82,
                  ),
                  itemBuilder: (BuildContext c, int i) => _entry(
                    entries[i],
                    onTap: () => _onEntryTap(entries[i].$2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              children: <Widget>[
                _SettingRow(
                  icon: Icons.dark_mode_outlined,
                  title: '外观',
                  value: ThemeModel.labelOf(theme.mode),
                  onTap: _pickTheme,
                ),
                const Divider(height: 1, color: AppColors.divider),
                _SettingRow(
                  icon: Icons.straighten,
                  title: '单位设置',
                  value: p.unitType == 0 ? '公制' : '英制',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const UnitSettingPage(),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _SettingRow(
                  icon: Icons.language,
                  title: '地区与语言',
                  value: p.region,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RegionLanguageSettingPage(),
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _SettingRow(
                  icon: Icons.delete_sweep_outlined,
                  title: '清除全部本地数据',
                  value: '',
                  danger: true,
                  onTap: _wipe,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '食卡卡 · 本地无限制版 4.0.2',
              style: AppTextStyle.caption.copyWith(fontSize: 10.5),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              '数据存储于本机 · 不联网 · 无账号',
              style: AppTextStyle.caption.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  void _onEntryTap(String label) {
    final AppLocalizations l = AppLocalizations.of(context);
    if (label == '我的食谱') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const MyRecipePage()),
      );
      return;
    }
    if (label == '身体数据') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BodyDataPage()),
      );
      return;
    }
    if (label == '收藏') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const FoodListPage(onlyCollected: true),
        ),
      );
      return;
    }
    if (label == 'AI 拍照识食') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AiFoodPhotoPage()),
      );
      return;
    }
    if (label == '自定义运动') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const SportCustomManagerPage(),
        ),
      );
      return;
    }
    if (label == '自定义食物') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const FoodCustomManagerPage(),
        ),
      );
      return;
    }
    if (label == 'AI 供应商') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AiProviderPage()),
      );
      return;
    }
    if (label == '徽章') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BadgePage()),
      );
      return;
    }
    if (label == '记录热力图') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const HotMapPage()),
      );
      return;
    }
    if (label == '分享卡片') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SharePage()),
      );
      return;
    }
    if (label == '体脂秤') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ScalePage()),
      );
      return;
    }
    if (label == '目标与计划') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TargetPlanPage()),
      );
      return;
    }
    if (label == '饮食日记') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NoteListPage()),
      );
      return;
    }
    if (label == '数据导出') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BackupPage()),
      );
      return;
    }
    if (label == l.unitSetting) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const UnitSettingPage()),
      );
      return;
    }
    if (label == l.regionLanguage) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const RegionLanguageSettingPage(),
        ),
      );
      return;
    }
    if (label == '外观') {
      _pickTheme();
      return;
    }
    if (label == '清除数据') {
      _wipe();
      return;
    }
    if (label == '关于') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AboutPage()),
      );
      return;
    }
    _toast('$label 开发中');
  }

  Widget _entry((String, String) spec, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Image.asset(
              spec.$1,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.circle_outlined,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            spec.$2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onEdit});

  final Profile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryWash, AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryPale, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          ClipOval(
            child: Image.asset(
              profile.sex == 2
                  ? 'assets/images/3.0x/pic_woman.png'
                  : 'assets/images/3.0x/pic_man.png',
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                color: AppColors.primaryPale,
                child: Text(
                  profile.name.characters.first,
                  style: AppTextStyle.titleMedium,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '本地',
                        style: AppTextStyle.caption.copyWith(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${profile.height.toStringAsFixed(0)}cm · '
                  '${profile.weight.toStringAsFixed(1)}kg · '
                  '目标 ${profile.targetWeight.toStringAsFixed(1)}kg',
                  style: AppTextStyle.caption,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.primaryPale),
              ),
              child: Text(
                '编辑资料',
                style: AppTextStyle.caption.copyWith(
                  color: AppColors.primaryDeep,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.streak,
    required this.totalDays,
    required this.profile,
  });

  final int streak;
  final int totalDays;
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          _cell('连续记录', '$streak', '天'),
          _divider(),
          _cell('累计记录', '$totalDays', '天'),
          _divider(),
          _cell('BMI', profile.bmi <= 0 ? '—' : profile.bmi.toStringAsFixed(1),
              profile.bmiLevel),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 0.6, height: 26, color: AppColors.divider);

  Widget _cell(String label, String value, String unit) => Expanded(
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: AppTextStyle.numberSmall.copyWith(
                fontSize: 19,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyle.caption.copyWith(fontSize: 10)),
            if (unit.isNotEmpty)
              Text(
                unit,
                style: AppTextStyle.caption.copyWith(fontSize: 9),
              ),
          ],
        ),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color color = danger ? AppColors.error : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        child: Row(
          children: <Widget>[
            Icon(icon,
                size: 17, color: danger ? AppColors.error : AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
                child: Text(title,
                    style: AppTextStyle.bodyMedium.copyWith(color: color))),
            if (value.isNotEmpty) Text(value, style: AppTextStyle.caption),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                size: 16, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.hint = '',
    this.suffix = '',
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String suffix;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 64,
          child: Text(label, style: AppTextStyle.label),
        ),
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    style: AppTextStyle.bodyMedium,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: AppTextStyle.bodyMedium
                          .copyWith(color: AppColors.textHint),
                    ),
                  ),
                ),
                if (suffix.isNotEmpty)
                  Text(suffix, style: AppTextStyle.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
