import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/Profile.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';

/// 单位设置 — 对应原工程「我的 / 设置 / 单位设置」。
///
/// 视觉证据：`images/3.0x/` 中的设置项统一是 16pt 圆角白卡 + 14pt 内间距，
/// 选中态用品牌主色 `#5CB370`；说明卡底色 `#E6FBEB`（AppColors.primaryWash）。
/// 数据：`User.unitType`（0 公制 / 1 英制）经 `UserModel.save` 落盘。
class UnitSettingPage extends StatefulWidget {
  const UnitSettingPage({super.key});

  @override
  State<UnitSettingPage> createState() => _UnitSettingPageState();
}

class _UnitSettingPageState extends State<UnitSettingPage> {
  /// 能量：0 千卡 (kcal) / 1 千焦 (kJ)
  int _energy = 0;

  /// 体重：0 公斤 (kg) / 1 磅 (lb) / 2 斤
  int _weight = 0;

  /// 身高：0 厘米 (cm) / 1 英尺英寸 (ft/in)
  int _height = 0;

  /// 容量：0 毫升 (ml) / 1 液量盎司 (fl oz)
  int _volume = 0;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // 回显历史设置：已存英制时，体重 / 身高 / 容量回到英制选项
    if (context.read<ProfileModel>().profile.unitType == 1) {
      _weight = 1;
      _height = 1;
      _volume = 1;
    }
  }

  /// 任一维度选了英制（非公制默认选项）即整体按英制保存，能量项同样参与判定
  bool get _isImperial =>
      _energy == 1 || _weight > 0 || _height == 1 || _volume == 1;

  Future<void> _save() async {
    if (_saving) return;
    final ProfileModel model = context.read<ProfileModel>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int next = _isImperial ? 1 : 0;
    setState(() => _saving = true);
    await model.patch((Profile p) => p.copyWith(unitType: next));
    if (!mounted) return;
    setState(() => _saving = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('单位设置已保存')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('单位设置'),
        centerTitle: true,
        elevation: 0.5,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyle.titleSmall.copyWith(fontSize: 17),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: <Widget>[
          AppCard(
            color: AppColors.primaryWash,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '单位设置只影响展示与录入，底层数据始终以公制存储，切换不会改变历史记录数值。',
                    style: AppTextStyle.bodySmall
                        .copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _group(
            title: '能量单位',
            icon: Icons.local_fire_department_outlined,
            options: const <String>['千卡 (kcal)', '千焦 (kJ)'],
            selected: _energy,
            onChanged: (int i) => setState(() => _energy = i),
            note: '1 kcal = 4.184 kJ，中国包装食品成分表常用千焦标注。',
          ),
          const SizedBox(height: 14),
          _group(
            title: '体重单位',
            icon: Icons.monitor_weight_outlined,
            options: const <String>['公斤 (kg)', '磅 (lb)', '斤'],
            selected: _weight,
            onChanged: (int i) => setState(() => _weight = i),
          ),
          const SizedBox(height: 14),
          _group(
            title: '身高单位',
            icon: Icons.straighten_rounded,
            options: const <String>['厘米 (cm)', '英尺英寸 (ft/in)'],
            selected: _height,
            onChanged: (int i) => setState(() => _height = i),
          ),
          const SizedBox(height: 14),
          _group(
            title: '容量单位',
            icon: Icons.local_drink_outlined,
            options: const <String>['毫升 (ml)', '液量盎司 (fl oz)'],
            selected: _volume,
            onChanged: (int i) => setState(() => _volume = i),
          ),
          const SizedBox(height: 26),
          GreenButton(text: '保存', loading: _saving, onTap: _save),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '换单位不会丢数据，放心切换哦~',
              style: AppTextStyle.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _group({
    required String title,
    required IconData icon,
    required List<String> options,
    required int selected,
    required ValueChanged<int> onChanged,
    String? note,
  }) {
    final String? hint = note;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(title: title, icon: icon),
          const SizedBox(height: 2),
          for (int i = 0; i < options.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            _OptionRow(
              label: options[i],
              selected: selected == i,
              onTap: () => onChanged(i),
            ),
          ],
          if (hint != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              hint,
              style: AppTextStyle.caption.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

/// 单选项行：左侧名称，右侧单选圆点 / 主色对勾
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 11),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: AppTextStyle.bodyMedium.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 19,
              color: selected ? AppColors.primary : AppColors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}
