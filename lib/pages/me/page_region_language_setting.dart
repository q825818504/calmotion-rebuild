import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../view_model/language_model.dart';
import '../../widget/app_card.dart';

/// 地区与语言 — 对应原工程「我的 / 设置 / 地区与语言」。
///
/// 真实文案来源：`libapp.so` 中的
/// `地区设置将影响 [食物数据库] 来源，请正确设置地区，可确保搜索结果优先匹配当地品牌和食物。`
/// 行为：切换即时生效（`setRegionAndMaybeLocale` / `setLocale`），无需保存按钮。
class RegionLanguageSettingPage extends StatefulWidget {
  const RegionLanguageSettingPage({super.key});

  @override
  State<RegionLanguageSettingPage> createState() =>
      _RegionLanguageSettingPageState();
}

class _RegionLanguageSettingPageState extends State<RegionLanguageSettingPage> {
  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
      );
  }

  void _onRegion(RegionBean bean) {
    context.read<LanguageModel>().setRegionAndMaybeLocale(bean.code);
    setState(() {});
    _toast('已切换到 ${bean.name} 啦，食物库会优先匹配当地品牌~');
  }

  void _onLanguage(AppLanguage item) {
    context.read<LanguageModel>().setLocale(Locale(item.code));
    setState(() {});
    _toast('语言已切换为 ${item.nativeLabel}');
  }

  @override
  Widget build(BuildContext context) {
    final LanguageModel lang = context.watch<LanguageModel>();
    final String languageCode = lang.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('地区与语言'),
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
                    Icons.public_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '地区设置将影响 [食物数据库] 来源，请正确设置地区，可确保搜索结果优先匹配当地品牌和食物。',
                    style: AppTextStyle.bodySmall
                        .copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 地区 ──────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(title: '地区', icon: Icons.place_outlined),
                const SizedBox(height: 2),
                for (int i = 0;
                    i < LanguageModel.regions.length;
                    i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1, color: AppColors.divider),
                  _ChoiceRow(
                    label: LanguageModel.regions[i].name,
                    tail: LanguageModel.regions[i].code,
                    selected: lang.region == LanguageModel.regions[i].code,
                    onTap: () => _onRegion(LanguageModel.regions[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 语言 ──────────────────────────────────────────────
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(
                  title: '语言',
                  icon: Icons.translate_rounded,
                ),
                const SizedBox(height: 2),
                for (int i = 0; i < AppLanguage.all.length; i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1, color: AppColors.divider),
                  _ChoiceRow(
                    label: AppLanguage.all[i].nativeLabel,
                    tail: AppLanguage.all[i].label ==
                            AppLanguage.all[i].nativeLabel
                        ? null
                        : AppLanguage.all[i].label,
                    selected: languageCode == AppLanguage.all[i].code,
                    onTap: () => _onLanguage(AppLanguage.all[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '切换语言后部分内容需要重新进入页面才会刷新。',
              style: AppTextStyle.caption.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '当前：${lang.regionBean.name} · $languageCode',
              style: AppTextStyle.caption,
            ),
          ),
        ],
      ),
    );
  }
}

/// 选择行：左侧名称（右侧可选副标），选中态主色对勾
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.tail,
  });

  final String label;
  final String? tail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? extra = tail;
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
            if (extra != null) ...<Widget>[
              Text(extra, style: AppTextStyle.caption),
              const SizedBox(width: 8),
            ],
            SizedBox(
              width: 18,
              child: selected
                  ? const Icon(
                      Icons.check,
                      size: 17,
                      color: AppColors.primary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
