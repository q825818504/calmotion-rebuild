import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../l10n/app_localizations.dart';
import '../../network/result.dart';
import '../../view_model/language_model.dart';
import '../../view_model/user_model.dart';
import '../../widget/app_card.dart';
import '../page_home.dart';

/// 手机号登录 — 对应原工程 `lib/pages/me/page_phone_login.dart`。
///
/// 接口：`getSmsCodeByLogin` → `loginByPhoneWithCode`
/// 视觉：`images/3.0x/login_logo@3x.png` + `login_five_star.png`
class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();

  bool _agree = false;
  bool _loading = false;
  int _countdown = 0;
  String _region = '+86';
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  bool get _phoneValid => _phone.text.trim().length >= 6;
  bool get _codeValid => _code.text.trim().length >= 4;
  bool get _canSubmit => _phoneValid && _codeValid && _agree && !_loading;

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _sendCode() async {
    if (!_phoneValid) {
      _toast('请输入正确的手机号');
      return;
    }
    if (_countdown > 0) return;
    final UserModel user = context.read<UserModel>();
    final ApiResult r = await user.getSmsCodeByLogin(_phone.text.trim());
    if (!mounted) return;
    if (r.isOk) {
      _toast('验证码已发送');
      setState(() => _countdown = 60);
      _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() => _countdown--);
        if (_countdown <= 0) t.cancel();
      });
      _codeFocus.requestFocus();
    } else {
      _toast(r.msg.isEmpty ? '发送失败，请稍后重试' : r.msg);
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) {
      if (!_agree) _toast('请先阅读并同意用户协议与隐私协议');
      return;
    }
    setState(() => _loading = true);
    final UserModel user = context.read<UserModel>();
    final ApiResult r = await user.loginByPhoneWithCode(
      phone: _phone.text.trim(),
      code: _code.text.trim(),
      region: context.read<LanguageModel>().region,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (r.isOk) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
        (Route<dynamic> route) => false,
      );
      return;
    }
    // 演示模式：无后端时直接进入（保持可预览）
    if (r.code == -1) {
      await user.save(user.user.copyWith(
        token: 'local-demo-token',
        userName: '食卡卡用户',
      ));
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
        (Route<dynamic> route) => false,
      );
      return;
    }
    _toast(r.msg.isEmpty ? '登录失败' : r.msg);
  }

  @override
  Widget build(BuildContext context) {
    final LanguageModel lang = context.watch<LanguageModel>();
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(height: MediaQuery.of(context).size.height * 0.08),
              Center(
                child: Image.asset(
                  'assets/images/3.0x/login_logo@3x.png',
                  width: w * 0.4,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  '欢迎使用食卡卡',
                  style: TextStyle(
                    fontFamily: AppTextStyle.fontPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  '记录饮食热量 · 科学管理身体',
                  style: AppTextStyle.caption,
                ),
              ),
              const SizedBox(height: 34),

              // 手机号
              _Field(
                child: Row(
                  children: <Widget>[
                    GestureDetector(
                      onTap: _pickRegion,
                      child: Row(
                        children: <Widget>[
                          Text(_region, style: AppTextStyle.bodyLarge),
                          const Icon(Icons.keyboard_arrow_down,
                              size: 16, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(width: 0.6, height: 18, color: AppColors.divider),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(15),
                        ],
                        style: AppTextStyle.bodyLarge,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: '请输入手机号',
                          hintStyle: AppTextStyle.bodyLarge
                              .copyWith(color: AppColors.textHint),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 验证码
              _Field(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _code,
                        focusNode: _codeFocus,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        style: AppTextStyle.bodyLarge,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: '请输入验证码',
                          hintStyle: AppTextStyle.bodyLarge
                              .copyWith(color: AppColors.textHint),
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    GestureDetector(
                      onTap: _countdown > 0 ? null : _sendCode,
                      behavior: HitTestBehavior.opaque,
                      child: Text(
                        _countdown > 0 ? '${_countdown}s 后重发' : '获取验证码',
                        style: AppTextStyle.label.copyWith(
                          color: _countdown > 0
                              ? AppColors.textHint
                              : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),
              GreenButton(
                text: '登录 / 注册',
                loading: _loading,
                enable: _canSubmit,
                onTap: _submit,
              ),
              const SizedBox(height: 14),

              // 协议
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GestureDetector(
                    onTap: () => setState(() => _agree = !_agree),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, right: 6),
                      child: Icon(
                        _agree
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 15,
                        color: _agree ? AppColors.primary : AppColors.textHint,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: AppTextStyle.caption,
                        children: <InlineSpan>[
                          const TextSpan(text: '已阅读并同意'),
                          TextSpan(
                            text: '《用户协议》',
                            style: AppTextStyle.caption
                                .copyWith(color: AppColors.primary),
                          ),
                          const TextSpan(text: '与'),
                          TextSpan(
                            text: '《隐私协议》',
                            style: AppTextStyle.caption
                                .copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  const Expanded(child: Divider(color: AppColors.divider)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('其他方式登录', style: AppTextStyle.caption),
                  ),
                  const Expanded(child: Divider(color: AppColors.divider)),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _ThirdLogin(
                    asset: 'assets/images/3.0x/icon_wechat@3x.png',
                    label: '微信',
                    color: AppColors.wechat,
                    onTap: () => _toast('微信登录需在真机安装微信后使用'),
                  ),
                  const SizedBox(width: 26),
                  _ThirdLogin(
                    asset: 'assets/images/3.0x/icon_qq@3x.png',
                    label: 'QQ',
                    color: AppColors.info,
                    onTap: () => _toast('QQ 登录需在真机安装 QQ 后使用'),
                  ),
                  const SizedBox(width: 26),
                  _ThirdLogin(
                    icon: Icons.apple,
                    label: 'Apple',
                    color: AppColors.textPrimary,
                    onTap: () => _toast('当前平台暂不支持'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: _pickLanguage,
                  child: Text(
                    '${lang.regionBean.name} · ${lang.locale.languageCode.toUpperCase()}',
                    style: AppTextStyle.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickRegion() async {
    final LanguageModel lang = context.read<LanguageModel>();
    final String? code = await showModalBottomSheet<String>(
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
              child: Text('选择国家 / 地区', style: AppTextStyle.titleSmall),
            ),
            const Divider(height: 1),
            for (final RegionBean r in LanguageModel.regions.take(6))
              ListTile(
                dense: true,
                title: Text(r.name, style: AppTextStyle.bodyMedium),
                trailing: r.code == lang.region
                    ? const Icon(Icons.check, size: 16, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(c).pop(r.code),
              ),
          ],
        ),
      ),
    );
    if (code != null) {
      lang.setRegion(code);
      setState(() {
        _region = switch (code) {
          'HK' => '+852',
          'TW' => '+886',
          'JP' => '+81',
          'KR' => '+82',
          'US' || 'CA' => '+1',
          'GB' => '+44',
          'SG' => '+65',
          _ => '+86',
        };
      });
    }
  }

  Future<void> _pickLanguage() async {
    final LanguageModel lang = context.read<LanguageModel>();
    await showModalBottomSheet<void>(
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
              child: Text('语言 / Language', style: AppTextStyle.titleSmall),
            ),
            const Divider(height: 1),
            for (final AppLanguage a in AppLanguage.all)
              ListTile(
                dense: true,
                title: Text(a.nativeLabel, style: AppTextStyle.bodyMedium),
                trailing: lang.locale.languageCode == a.code
                    ? const Icon(Icons.check, size: 16, color: AppColors.primary)
                    : null,
                onTap: () {
                  lang.setLocale(Locale(a.code));
                  Navigator.of(c).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _ThirdLogin extends StatelessWidget {
  const _ThirdLogin({
    this.asset,
    this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String? asset;
  final IconData? icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: asset != null
                ? Image.asset(asset!, width: 22, height: 22)
                : Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: 5),
          Text(label, style: AppTextStyle.caption.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
