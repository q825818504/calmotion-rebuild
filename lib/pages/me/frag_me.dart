import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/User.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../view_model/user_model.dart';
import '../../widget/app_card.dart';
import 'page_region_language_setting.dart';
import 'page_unit_setting.dart';
import 'page_phone_login.dart';

/// 「我的」（原工程 `lib/pages/me/frag_me.dart`）：
/// 用户卡 / AI 电量·积分·连续签到 / VIP 引导 / 功能宫格 / 退出登录。
class MeFragment extends StatefulWidget {
  const MeFragment({super.key});

  @override
  State<MeFragment> createState() => _MeFragmentState();
}

class _MeFragmentState extends State<MeFragment>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  void _toast(String msg) {
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(msg),
        behavior: SnackBarBehavior.floating, duration: const Duration(milliseconds: 1400),
      ));
  }

  void _todo([String msg = '功能开发中']) => _toast(msg);

  void _openLogin() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PhoneLoginPage()));

  Future<void> _logout() async {
    final bool? ok = await showDialog<bool>(context: context, builder: (BuildContext ctx) => AlertDialog(
        content: const Text('确定退出当前账号吗？'), actions: <Widget>[TextButton(onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('退出'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (!mounted) return;
    await context.read<UserModel>().logout();
    if (!mounted) return;
    _toast('已退出登录');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final AppLocalizations l = AppLocalizations.of(context);
    final UserModel model = context.watch<UserModel>();
    final User u = model.user;
    final bool login = model.isLogin;
    final List<(String, String)> entries = <(String, String)>[('assets/images/3.0x/me_profile.png', l.bodyData),
      ('assets/images/3.0x/me_plan.png', l.myPlan), ('assets/images/3.0x/me_custom_food.png', l.myRecipe),
      ('assets/images/3.0x/me_collected.png', '收藏'), ('assets/images/3.0x/me_device.png', l.deviceManager),
      ('assets/images/3.0x/me_invite_fri.png', l.inviteFriend), ('assets/images/3.0x/icon_shop.png', l.integral),
      ('assets/images/3.0x/me_target.png', l.unitSetting), ('assets/images/3.0x/icon_goals.png', l.regionLanguage),
      ('assets/images/3.0x/me_ai_sport.png', l.help), ('assets/images/3.0x/trophy.png', l.about),
      ('assets/images/3.0x/me_custom_sport.png', l.settings),
    ];

    return SafeArea(bottom: false, child: ListView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 26),
        children: <Widget>[_ProfileCard(
            user: u, login: login, onEdit: login ? _todo : _openLogin, onTap: login ? null : _openLogin,
          ), const SizedBox(height: 12), _StatCard(user: u, login: login), const SizedBox(height: 12), _VipCard(isVip: model.isVip,
            endTime: u.vipEndTime, onTap: () => _todo('会员中心开发中'),
          ), const SizedBox(height: 12), AppCard(padding: const EdgeInsets.fromLTRB(4, 14, 4, 8), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[const Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                  child: SectionTitle(title: '我的服务', icon: Icons.grid_view_rounded,
                  ),
                ), const SizedBox(height: 8), GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero, itemCount: entries.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, mainAxisSpacing: 4, childAspectRatio: 0.82,
                  ), itemBuilder: (BuildContext context, int i) => _entry(entries[i]),
                ),
              ],
            ),
          ), if (login)...<Widget>[const SizedBox(height: 16), AppCard(padding: const EdgeInsets.symmetric(vertical: 14), onTap: _logout,
              child: Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[const Icon(Icons.logout_rounded, size: 15,
                    color: AppColors.textSecondary,
                  ), const SizedBox(width: 6), Text(l.logout, style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 宫格入口分发：已实现的页面真实跳转，其余保持占位提示
  void _onEntryTap(String label) {
    final AppLocalizations l = AppLocalizations.of(context);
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
    _todo('$label 功能开发中');
  }

  Widget _entry((String, String) spec) {
    return GestureDetector(onTap: () => _onEntryTap(spec.$2), behavior: HitTestBehavior.opaque,
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[Container(width: 40, height: 40, padding: const EdgeInsets.all(8), decoration: BoxDecoration(
              color: AppColors.primaryWash, borderRadius: BorderRadius.circular(13),
            ), child: Image.asset(spec.$1, fit: BoxFit.contain),
          ), const SizedBox(height: 5), Text(spec.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyle.caption.copyWith(
              fontSize: 10.5, color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 顶部用户卡（渐变浅绿）
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.user, required this.login, required this.onEdit, this.onTap,
  });

  final User user;
  final bool login;
  final VoidCallback onEdit;
  final VoidCallback? onTap;

  String get _nickname => login ? (user.userName.isNotEmpty ? user.userName : '食卡卡用户') : '未登录';

  String get _subtitle {
    if (!login) return '登录后同步体重、饮食与训练计划';
    final int n = user.phone.length;
    if (n < 7) return '完善资料，让 AI 更懂你';
    return '${user.phone.substring(0, 3)}****${user.phone.substring(n - 4)}';
  }

  Widget _avatar() {
    final Widget local = Image.asset(user.sex == 1 ? 'assets/images/3.0x/pic_man.png' : 'assets/images/3.0x/pic_woman.png', width: 62,
      height: 62, fit: BoxFit.cover,
    );
    return Container(width: 62, height: 62, decoration: BoxDecoration(shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2.5),
      ), child: ClipOval(child: user.avatarUrl.isEmpty ? local : Image.network(user.avatarUrl, width: 62,
          height: 62, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => local,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: Container(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            colors: <Color>[AppColors.primaryWash, Colors.white],
          ), border: Border.all(color: AppColors.primaryPale),
        ), child: Padding(padding: const EdgeInsets.fromLTRB(16, 18, 12, 18), child: Row(children: <Widget>[_avatar(),
              const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[Text(_nickname,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyle.titleMedium,
                    ), const SizedBox(height: 5), if (login) Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[if (user.isVip) PillTag(text: user.vipType >= 2 ? 'Premium Plus' : 'Premium', color: AppColors.vipGold,
                              filled: true, icon: Icons.workspace_premium_rounded,
                            ), Text(_subtitle, style: AppTextStyle.caption.copyWith(fontSize: 11),
                          ),
                        ],
                      ) else const PillTag(text: '点击登录', color: AppColors.primary, icon: Icons.login_rounded,
                      ),
                  ],
                ),
              ), const SizedBox(width: 6), GestureDetector(onTap: onEdit, behavior: HitTestBehavior.opaque, child: Container(padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999), border: Border.all(color: AppColors.primaryPale),
                  ), child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[Text(login ? '编辑资料' : '去登录',
                      style: AppTextStyle.caption.copyWith(
                          fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600,
                        ),
                      ), const Icon(Icons.chevron_right, size: 12, color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// AI 电量 / 积分 / 连续签到
class _StatCard extends StatelessWidget {
  const _StatCard({required this.user, required this.login});

  final User user;
  final bool login;

  Widget _cell(String value, String label, Color color) => Expanded(child: Column(children: <Widget>[Text(value,
              style: AppTextStyle.numberMedium.copyWith(color: color, fontSize: 22),
            ), const SizedBox(height: 2), Text(label, style: AppTextStyle.caption.copyWith(fontSize: 11)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AppCard(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4), child: Row(children: <Widget>[
          _cell(login ? '${user.aiBattery}' : '--', 'AI 电量', AppColors.primary), Container(width: 1, height: 26,
              color: AppColors.divider),
          _cell(login ? '${user.integral}' : '--', '积分', AppColors.vipGold), Container(width: 1, height: 26,
              color: AppColors.divider),
          _cell(login ? '${user.signDays}' : '--', '连续签到', AppColors.info),
        ],
      ),
    );
  }
}

/// VIP 引导卡（`vip_bg.png` 背景 + 浅金渐变遮罩）
class _VipCard extends StatelessWidget {
  const _VipCard({
    required this.isVip, required this.endTime, required this.onTap,
  });

  final bool isVip;
  final String endTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(height: 100, child: Stack(children: <Widget>[
            Positioned.fill(child: Image.asset('assets/images/3.0x/vip_bg.png', fit: BoxFit.cover,
              ),
            ), Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft,
                    end: Alignment.centerRight, colors: <Color>[AppColors.vipCream.withValues(alpha: 0.96),
                        Colors.white.withValues(alpha: 0.6),
                    ],
                  ),
                ),
              ),
            ), Padding(padding: const EdgeInsets.fromLTRB(14, 14, 12, 14), child: Row(children: <Widget>[Image.asset(
                    'assets/images/3.0x/v_crown.png', width: 34, height: 34, fit: BoxFit.contain,
                  ), const SizedBox(width: 10), Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text(isVip ? 'Premium 会员' : '开通 Premium',
                          style: AppTextStyle.titleSmall.copyWith(color: const Color(0xFF6B4E12),
                          ),
                        ), const SizedBox(height: 3), Text(isVip && endTime.isNotEmpty ? '有效期至 $endTime' : '解锁 AI Health Agent 全功能', maxLines: 2,
                          overflow: TextOverflow.ellipsis, style: AppTextStyle.caption.copyWith(fontSize: 11,
                              color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ), const SizedBox(width: 8), GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8,
                      ), decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), gradient: const LinearGradient(colors: <Color>[
                            AppColors.vipGoldLight, AppColors.vipGold,
                          ],
                        ), boxShadow: <BoxShadow>[BoxShadow(color: AppColors.vipGold.withValues(alpha: 0.42),
                            blurRadius: 10, offset: const Offset(0, 3),
                          ),
                        ],
                      ), child: Text(isVip ? '续费' : '立即开通', style: AppTextStyle.label.copyWith(color: AppColors.darkSurface, fontWeight: FontWeight.w700,
                        ),
                      ),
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
}
