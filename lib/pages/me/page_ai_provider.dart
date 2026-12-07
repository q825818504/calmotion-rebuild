import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ai/ai_client.dart';
import '../../ai/ai_provider.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../widget/app_card.dart';

/// AI 供应商配置页
///
/// 参考 magpie 的接入方式：OpenAI 兼容端点 + Bearer key + model 名。
/// 内置 OpenCode Go（`https://opencode.ai/inference/go/openai/v1`）与
/// Magpie 本地网关（`http://127.0.0.1:3425/v1`）两个预设，也支持自定义。
class AiProviderPage extends StatefulWidget {
  const AiProviderPage({super.key});

  @override
  State<AiProviderPage> createState() => _AiProviderPageState();
}

class _AiProviderPageState extends State<AiProviderPage> {
  late AiProvider _p;
  late final TextEditingController _base;
  late final TextEditingController _key;
  late final TextEditingController _model;
  late final TextEditingController _prompt;

  bool _showKey = false;
  bool _busy = false;
  String _status = '';
  bool _statusIsError = false;
  List<String> _models = const <String>[];

  @override
  void initState() {
    super.initState();
    _p = AiProvider.load();
    // 未配置时给一份可用默认值，省得用户从空白开始填
    if (_p.baseUrl.isEmpty && _p.model.isEmpty) {
      _p = AiProvider.presets.first;
    }
    _base = TextEditingController(text: _p.baseUrl);
    _key = TextEditingController(text: _p.apiKey);
    _model = TextEditingController(text: _p.model);
    _prompt = TextEditingController(text: _p.systemPrompt);
  }

  @override
  void dispose() {
    _base.dispose();
    _key.dispose();
    _model.dispose();
    _prompt.dispose();
    super.dispose();
  }

  void _applyPreset(AiProvider preset) {
    setState(() {
      _p = preset;
      _base.text = preset.baseUrl;
      _model.text = preset.model;
      _status = '';
      _models = const <String>[];
    });
  }

  AiProvider _collect() => _p.copyWith(
        baseUrl: _base.text.trim(),
        apiKey: _key.text.trim(),
        model: _model.text.trim(),
        systemPrompt: _prompt.text,
      );

  Future<void> _save() async {
    final AiProvider cur = _collect();
    if (cur.baseUrl.trim().isEmpty) {
      _toast('请填写端点地址', error: true);
      return;
    }
    await AiProvider.save(cur);
    if (!mounted) return;
    setState(() => _p = cur);
    _toast('已保存');
  }

  Future<void> _test() async {
    final AiProvider cur = _collect();
    if (!cur.configured) {
      setState(() {
        _status = '端点、密钥、模型三项都要填才能测试';
        _statusIsError = true;
      });
      return;
    }
    setState(() {
      _busy = true;
      _status = '正在请求…';
      _statusIsError = false;
    });
    try {
      final String reply = await AiClient(cur).chat(
        const <ChatMessage>[ChatMessage('user', '只回复两个字：正常')],
      );
      // 测试通过就顺手保存，避免「填完忘了点保存」
      await AiProvider.save(cur);
      if (!mounted) return;
      setState(() {
        _p = cur;
        _status = '连接成功，已自动保存：${reply.trim().length > 40 ? '${reply.trim().substring(0, 40)}…' : reply.trim()}';
        _statusIsError = false;
      });
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() {
        _status = '失败：${e.message}';
        _statusIsError = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = '失败：$e';
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadModels() async {
    final AiProvider cur = _collect();
    if (cur.apiKey.trim().isEmpty) {
      _toast('请先填写 API Key', error: true);
      return;
    }
    setState(() {
      _busy = true;
      _status = '正在拉取模型列表…';
      _statusIsError = false;
    });
    try {
      final List<String> list = await AiClient(cur).models();
      if (!mounted) return;
      setState(() {
        _models = list;
        _status = list.isEmpty
            ? '端点没有返回模型列表，可直接手填模型名'
            : '拉取到 ${list.length} 个模型，点下方标签可选中';
        _statusIsError = list.isEmpty;
      });
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() {
        _status = '拉取失败：${e.message}';
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        backgroundColor: error ? AppColors.error : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI 供应商'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: <Widget>[
          TextButton(
            onPressed: _busy ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          // ── 预设 ──
          const SectionTitle(title: '选择供应商'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final AiProvider p in AiProvider.presets)
                GestureDetector(
                  onTap: () => _applyPreset(p),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _p.id == p.id
                          ? AppColors.primary
                          : AppColors.primaryWash,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      p.name,
                      style: AppTextStyle.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _p.id == p.id
                            ? Colors.white
                            : AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ── 端点 ──
          const SectionTitle(title: '端点与认证'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _field(
                  label: 'Base URL',
                  controller: _base,
                  hint: 'https://opencode.ai/inference/go/openai/v1',
                  onChanged: (String v) =>
                      setState(() => _p = _p.copyWith(baseUrl: v)),
                ),
                const SizedBox(height: 14),
                _field(
                  label: 'API Key',
                  controller: _key,
                  hint: 'oc_… 或任意 Bearer token',
                  obscure: !_showKey,
                  onChanged: (String v) =>
                      setState(() => _p = _p.copyWith(apiKey: v)),
                  trailing: IconButton(
                    iconSize: 18,
                    onPressed: () => setState(() => _showKey = !_showKey),
                    icon: Icon(
                      _showKey ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textHint,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _field(
                  label: '模型',
                  controller: _model,
                  hint: 'deepseek-v4.1-flash',
                  onChanged: (String v) =>
                      setState(() => _p = _p.copyWith(model: v)),
                  trailing: IconButton(
                    iconSize: 18,
                    tooltip: '拉取模型列表',
                    onPressed: _busy ? null : _loadModels,
                    icon: const Icon(Icons.refresh, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── 拉到的模型 ──
          if (_models.isNotEmpty) ...<Widget>[
            const SectionTitle(title: '可用模型', action: '点选填入'),
            const SizedBox(height: 8),
            AppCard(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final String m in _models)
                    GestureDetector(
                      onTap: () {
                        _model.text = m;
                        setState(() => _p = _p.copyWith(model: m));
                      },
                      behavior: HitTestBehavior.opaque,
                      child: PillTag(
                        text: m,
                        color: _model.text == m
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // ── 测试 ──
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined, size: 16),
                  label: const Text('保存配置'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _test,
                  icon: _busy
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bolt_outlined, size: 16),
                  label: Text(_busy ? '请稍候' : '测试连接'),
                ),
              ),
            ],
          ),
          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _status,
                style: AppTextStyle.caption.copyWith(
                  fontSize: 11,
                  height: 1.5,
                  color: _statusIsError ? AppColors.error : AppColors.primaryDeep,
                ),
              ),
            ),
          const SizedBox(height: 18),

          // ── 高级 ──
          const SectionTitle(title: '高级'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('温度', style: AppTextStyle.label),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Slider(
                        value: _p.temperature.clamp(0.0, 1.5),
                        min: 0,
                        max: 1.5,
                        divisions: 15,
                        label: _p.temperature.toStringAsFixed(1),
                        onChanged: (double v) => setState(
                            () => _p = _p.copyWith(temperature: v)),
                      ),
                    ),
                    Text(
                      _p.temperature.toStringAsFixed(1),
                      style: AppTextStyle.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('人设', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final MapEntry<String, String> e
                        in AiProvider.personas.entries)
                      GestureDetector(
                        onTap: () {
                          _prompt.text = e.value;
                          setState(() => _p = _p.copyWith(systemPrompt: e.value));
                        },
                        behavior: HitTestBehavior.opaque,
                        child: PillTag(
                          text: e.key,
                          color: _prompt.text.trim() == e.value.trim()
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('系统提示词', style: AppTextStyle.label),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _prompt,
                    maxLines: 6,
                    minLines: 4,
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.55,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── 说明 ──
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.info_outline,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text('如何获取 OpenCode Go 的密钥',
                        style: AppTextStyle.label),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '1. 访问 opencode.ai，订阅 OpenCode Go（\$10/月）\n'
                  '2. 在控制台创建 API Key，形如 oc_xxxxxxxx\n'
                  '3. 端点填 https://opencode.ai/inference/go/openai/v1\n'
                  '4. 模型名可点右侧刷新按钮从端点拉取\n\n'
                  '也可以指向本机的 Magpie 网关（127.0.0.1:3425），'
                  '由它把请求路由到多个供应商。\n\n'
                  '密钥只保存在本机 SharedPreferences（键 local.ai.provider），'
                  '不会上传到任何地方。',
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 11,
                    height: 1.7,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
    bool obscure = false,
    Widget? trailing,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyle.label),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.only(left: 10, right: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  onChanged: onChanged,
                  style: AppTextStyle.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: AppTextStyle.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.textHint,
                    ),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ],
    );
  }
}
