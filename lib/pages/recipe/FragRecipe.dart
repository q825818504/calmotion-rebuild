import 'package:flutter/material.dart';

import '../../bean/Recipe.dart';
import '../../local/local_repository.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../widget/app_card.dart';
import '../../bean/food.dart';
import '../../local/food_db.dart';
import 'package:provider/provider.dart';
import '../../bean/Profile.dart';
import '../../view_model/profile_model.dart';
import 'dart:convert';
import '../../ai/ai_client.dart';
import '../../ai/ai_provider.dart';

/// 食谱 — 对应原工程 `lib/pages/recipe/FragRecipe.dart`。
///
/// 三段式：
/// - `食谱推荐`：搜索 + 筛选 chips + 双列食谱卡
/// - `我的食谱`：空态 + 创建入口
/// - `AI 定制`：能力说明 + 免责声明 + 生成按钮
class RecipeFragment extends StatefulWidget {
  const RecipeFragment({super.key, this.initialTab = 0});

  /// 0 推荐 / 1 我的 / 2 AI
  final int initialTab;

  @override
  State<RecipeFragment> createState() => _RecipeFragmentState();
}

class _RecipeFragmentState extends State<RecipeFragment>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const List<String> _tabs = <String>['食谱推荐', '我的食谱', 'AI 定制'];
  static const List<String> _filters = <String>[
    '全部',
    '高蛋白',
    '低卡',
    '轻断食',
    '增肌',
  ];

  late int _tab = widget.initialTab;

  final LocalRepository _repo = LocalRepository.I;

  bool _aiBusy = false;
  String _aiError = '';
  List<Recipe> _recipes = const <Recipe>[];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
    FoodDb.I.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _loadRecipes() {
    _recipes = _repo.recipes();
  }

  String _filter = '全部';
  String _keyword = '';

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
      ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          _SegmentBar(
            tabs: _tabs,
            index: _tab,
            onChanged: (int i) => setState(() => _tab = i),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_tab == 0) return _recommend();
    if (_tab == 1) return _mine();
    return _ai();
  }

  // ── 食谱推荐 ────────────────────────────────────────────────
  Widget _recommend() {
    final Profile _p = context.watch<ProfileModel>().profile;
    final List<RecipeSpec> all = buildRecommended(_p.caloriePlan);
    final List<RecipeSpec> list = all.where((RecipeSpec e) {
      final bool byTag = _filter == '全部' || e.tag == _filter;
      final bool byKey = _keyword.isEmpty ||
          e.title.contains(_keyword) ||
          e.desc.contains(_keyword) ||
          e.items.any((RecipeItem it) => it.name.contains(_keyword));
      return byTag && byKey;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
      children: <Widget>[
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.search_rounded,
                size: 17,
                color: AppColors.textHint,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  onChanged: (String v) => setState(() => _keyword = v.trim()),
                  style: AppTextStyle.bodyMedium,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: '搜索食谱、食材或功效',
                    hintStyle: AppTextStyle.bodyMedium
                        .copyWith(color: AppColors.textHint, fontSize: 13),
                  ),
                ),
              ),
              Text(
                '筛选',
                style: AppTextStyle.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 30,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int i) {
              final bool on = _filters[i] == _filter;
              return GestureDetector(
                onTap: () => setState(() => _filter = _filters[i]),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: on ? AppColors.primary : AppColors.primaryWash,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _filters[i],
                    style: AppTextStyle.label.copyWith(
                      fontSize: 12,
                      color: on ? AppColors.textOnPrimary : AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (list.isEmpty)
          const EmptyView(
            asset: 'assets/images/3.0x/food_empty.png',
            text: '没有符合条件的食谱，换个关键词试试',
            height: 220,
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: list.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.74,
            ),
            itemBuilder: (BuildContext context, int i) => _RecipeCard(
              spec: list[i],
              onTap: () => _openDetail(list[i]),
            ),
          ),
      ],
    );
  }

  /// 调 AI 生成一套食谱
  Future<void> _generateAiRecipe() async {
    final AiProvider ap = AiProvider.load();
    if (!ap.configured) {
      setState(() {
        _aiError = '还没有配置 AI 供应商。\n'
            '请到「我的 → AI 供应商」填写端点、密钥与模型后再试；'
            '未配置时也可以直接用「食谱推荐」里按热量组合好的方案。';
      });
      return;
    }
    final Profile p = context.read<ProfileModel>().profile;
    final TextEditingController pref = TextEditingController();
    final bool? go = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(c).viewInsets.bottom + 16,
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
            Text('生成 AI 食谱', style: AppTextStyle.titleMedium),
            const SizedBox(height: 6),
            Text(
              '按每日 P_CAL kcal、蛋白 P_PRO ％ 生成',
              style: AppTextStyle.caption.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: 12),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F5),
                borderRadius: BorderRadius.circular(9),
              ),
              child: TextField(
                controller: pref,
                style: AppTextStyle.bodyMedium.copyWith(fontSize: 12.5),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: '饮食偏好（可留空）：低脂 / 素食 / 不吃海鲜…',
                  hintStyle: AppTextStyle.caption
                      .copyWith(fontSize: 11, color: AppColors.textHint),
                ),
              ),
            ),
            const SizedBox(height: 14),
            GreenButton(
              text: '开始生成',
              onTap: () => Navigator.of(c).pop(true),
            ),
          ],
        ),
      ),
    );
    if (go != true) return;
    final String prefText = pref.text.trim();
    pref.dispose();

    setState(() {
      _aiBusy = true;
      _aiError = '';
    });
    try {
      final String prompt = '你是营养师。为用户生成一日三餐食谱，只输出 JSON，不要任何其他文字：\n'
          '{"name":"食谱名","desc":"一句话说明","items":[{"name":"食物名","meal":1,"gram":100,"calorie":0,"carb":0,"protein":0,"fat":0}]}\n'
          '要求：\n'
          '- 每日总热量约 CAL kcal\n'
          '- 蛋白质占比约 PRO ％\n'
          '- meal: 1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐\n'
          '- calorie/carb/protein/fat 是该克数下的数值，不是每 100g\n'
          '- 用常见中式食材，6~10 条\n'
          'PREFLINE';
      final String filled = prompt
          .replaceAll('CAL', p.caloriePlan.toStringAsFixed(0))
          .replaceAll('PRO',
              (p.proteinPercent * 100).toStringAsFixed(0))
          .replaceAll('PREFLINE',
              prefText.isEmpty ? '' : '- 偏好：$prefText');
      final String raw = await AiClient(ap).chat(<ChatMessage>[
        ChatMessage.user(filled),
      ]);
      final RecipeSpec? spec = _parseAiRecipe(raw);
      if (!mounted) return;
      if (spec == null) {
        setState(() {
          _aiError = '模型返回的内容无法解析为食谱。\n原始返回：'
              '${raw.trim().length > 300 ? raw.trim().substring(0, 300) : raw.trim()}';
        });
        return;
      }
      setState(() => _aiError = '');
      await _openDetail(spec);
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => _aiError = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiError = '$e');
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  /// 把模型返回的 JSON 转成 RecipeSpec
  RecipeSpec? _parseAiRecipe(String raw) {
    final int i = raw.indexOf('{');
    final int j = raw.lastIndexOf('}');
    if (i < 0 || j <= i) return null;
    try {
      final dynamic d = jsonDecode(raw.substring(i, j + 1));
      if (d is! Map) return null;
      final dynamic list = d['items'];
      if (list is! List || list.isEmpty) return null;
      final List<RecipeItem> items = <RecipeItem>[];
      for (final dynamic e in list) {
        if (e is! Map) continue;
        final String name = (e['name'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        items.add(RecipeItem(
          name: name,
          meal: (e['meal'] is num) ? (e['meal'] as num).toInt() : 2,
          gram: (e['gram'] is num) ? (e['gram'] as num).toDouble() : 100,
          calorie:
              (e['calorie'] is num) ? (e['calorie'] as num).toDouble() : 0,
          carb: (e['carb'] is num) ? (e['carb'] as num).toDouble() : 0,
          protein:
              (e['protein'] is num) ? (e['protein'] as num).toDouble() : 0,
          fat: (e['fat'] is num) ? (e['fat'] as num).toDouble() : 0,
        ));
      }
      if (items.isEmpty) return null;
      return RecipeSpec(
        cover: _aiCover,
        title: (d['name'] ?? 'AI 定制食谱').toString(),
        desc: (d['desc'] ?? '模型生成，请核对热量').toString(),
        days: 7,
        tag: 'AI 生成',
        items: items,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _openDetail(RecipeSpec spec) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RecipeDetailPage(spec: spec),
      ),
    );
    if (saved == true && mounted) {
      setState(() => _tab = 1);
      _loadRecipes();
      _toast('已加入我的食谱');
    }
  }

  // ── 我的食谱 ────────────────────────────────────────────────
  Widget _mine() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
      children: <Widget>[
        if (_recipes.isEmpty)
          const EmptyView(
            asset: 'assets/images/3.0x/food_empty.png',
            text: '还没有食谱，点下面创建一个',
            height: 200,
          )
        else
          for (final Recipe r in _recipes)
            AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () => _showRecipeDetail(r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.titleSmall),
                      ),
                      GestureDetector(
                        onTap: () => _confirmDeleteRecipe(r),
                        behavior: HitTestBehavior.opaque,
                        child: const Icon(Icons.delete_outline,
                            size: 16, color: AppColors.textHint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${r.items.length} 项 · 约 ${r.dailyCalorie.toStringAsFixed(0)} kcal · '
                    '循环 ${r.days} 天',
                    style: AppTextStyle.caption.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: <Widget>[
                      for (final RecipeItem it in r.items.take(6))
                        PillTag(
                          text: '${it.mealName} ${it.name}',
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
        const SizedBox(height: 6),
        GreenButton(text: '创建食谱', onTap: _createRecipe),
        const SizedBox(height: 14),
        const AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.info_outline, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '创建时会按每日三餐自动搭配主食、优质蛋白与蔬菜，'
                  '生成后可自行调整；食谱只存在本机。',
                  style: TextStyle(
                    fontFamily: AppTextStyle.fontPrimary,
                    fontSize: 11,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 从内置食物库按早/午/晚组合一套食谱
  List<RecipeItem> _compose() {
    RecipeItem pick(String keyword, int meal, double gram) {
      final List<Food> hits = FoodDb.I.search(keyword, limit: 1);
      if (hits.isEmpty) {
        return RecipeItem(name: keyword, meal: meal, gram: gram);
      }
      final Food f = hits.first;
      final double factor = gram / 100.0;
      return RecipeItem(
        foodId: f.foodId,
        name: f.foodName,
        meal: meal,
        gram: gram,
        calorie: f.calorie * factor,
        carb: f.carbohydrate * factor,
        protein: f.protein * factor,
        fat: f.fat * factor,
      );
    }

    return <RecipeItem>[
      pick('燕麦', 1, 40),
      pick('牛奶', 1, 250),
      pick('鸡蛋', 1, 50),
      pick('米饭', 2, 150),
      pick('鸡胸', 2, 120),
      pick('西兰花', 2, 150),
      pick('红薯', 3, 150),
      pick('鲈鱼', 3, 120),
      pick('菠菜', 3, 150),
    ];
  }

  Future<void> _createRecipe() async {
    await FoodDb.I.load();
    final TextEditingController name =
        TextEditingController(text: '我的食谱 ${_recipes.length + 1}');
    int days = 7;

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
              Text('创建食谱', style: AppTextStyle.titleMedium),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 56,
                    child: Text('名称', style: AppTextStyle.label),
                  ),
                  Expanded(
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        controller: name,
                        style: AppTextStyle.bodyMedium,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 56,
                    child: Text('循环', style: AppTextStyle.label),
                  ),
                  for (final int d in <int>[3, 7, 14, 30])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setLocal(() => days = d),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: days == d
                                ? AppColors.primary
                                : AppColors.primaryWash,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$d 天',
                            style: AppTextStyle.caption.copyWith(
                              color: days == d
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
              const SizedBox(height: 14),
              GreenButton(
                  text: '生成并保存', onTap: () => Navigator.of(c).pop(true)),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;

    final List<RecipeItem> items = _compose();
    await _repo.saveRecipe(Recipe(
      name: name.text.trim().isEmpty ? '我的食谱' : name.text.trim(),
      days: days,
      items: items,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    if (!mounted) return;
    setState(_loadRecipes);
    _toast('食谱已创建');
  }

  Future<void> _confirmDeleteRecipe(Recipe r) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除食谱'),
        content: Text('确认删除「${r.name}」吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _repo.removeRecipe(r.id);
    if (!mounted) return;
    setState(_loadRecipes);
    _toast('已删除');
  }

  void _showRecipeDetail(Recipe r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(r.name, style: AppTextStyle.titleMedium),
              const SizedBox(height: 4),
              Text(
                '约 ${r.dailyCalorie.toStringAsFixed(0)} kcal · '
                '碳水 ${r.totalCarb.toStringAsFixed(0)}g · '
                '蛋白 ${r.totalProtein.toStringAsFixed(0)}g · '
                '脂肪 ${r.totalFat.toStringAsFixed(0)}g',
                style: AppTextStyle.caption,
              ),
              const SizedBox(height: 12),
              for (final RecipeItem it in r.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      PillTag(text: it.mealName, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(it.name,
                            style: AppTextStyle.bodyMedium
                                .copyWith(fontSize: 12.5)),
                      ),
                      Text('${it.gram.toStringAsFixed(0)}g',
                          style: AppTextStyle.caption.copyWith(fontSize: 10)),
                      const SizedBox(width: 8),
                      Text('${it.calorie.toStringAsFixed(0)} kcal',
                          style: AppTextStyle.caption.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── AI 定制 ────────────────────────────────────────────────
  Widget _ai() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Image.asset(
                    'assets/images/3.0x/jk_recipe_ai_pic.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('AI 定制食谱', style: AppTextStyle.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '依据你的身体数据实时生成',
                          style: AppTextStyle.caption.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '综合考量个人资料、热量与营养目标、喝水记录、慢性病、饮食偏好等，为你生成个性化食谱。',
                style: AppTextStyle.bodyMedium.copyWith(height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          color: AppColors.primaryWash,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '本食谱及达成效果仅为可能性预测，饮食内容不构成医学建议，实际效果因个人体质、生活习惯等差异而不同。',
                  style: AppTextStyle.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        GreenButton(
          text: _aiBusy ? '生成中…' : '生成 AI 食谱',
          onTap: _aiBusy ? null : _generateAiRecipe,
        ),
        if (_aiError.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          AppCard(
            child: Text(
              _aiError,
              style: AppTextStyle.caption.copyWith(
                fontSize: 10.5,
                height: 1.6,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 分段控件（选中态主色填充）
class _SegmentBar extends StatelessWidget {
  const _SegmentBar({
    required this.tabs,
    required this.index,
    required this.onChanged,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (int i) {
          final bool on = i == index;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: on
                      ? <BoxShadow>[
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  tabs[i],
                  style: AppTextStyle.label.copyWith(
                    color:
                        on ? AppColors.textOnPrimary : AppColors.textSecondary,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// 一套推荐食谱
///
/// 与「我的食谱」不同，这里是**按目标热量实时组合**的模板：
/// 菜名固定，克数随用户的每日预算缩放，热量与三宏由 FoodDb 现算。
class RecipeSpec {
  const RecipeSpec({
    required this.cover,
    required this.title,
    required this.desc,
    required this.days,
    required this.tag,
    required this.items,
  });

  final String cover;
  final String title;
  final String desc;
  final int days;
  final String tag;
  final List<RecipeItem> items;

  double get calorie =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.calorie);
  double get protein =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.protein);
  double get carb =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.carb);
  double get fat =>
      items.fold<double>(0, (double a, RecipeItem b) => a + b.fat);
}

const String _aiCover = 'assets/images/3.0x/jk_recipe_ai_pic.png';
const String _defCover = 'assets/images/3.0x/recipe_create_default.png';

/// 按每日预算生成推荐食谱。
///
/// 每套按早 25% / 午 40% / 晚 35% 分配热量，克数由目标热量反推，
/// 再从 FoodDb 取该食物的每 100g 营养折算 —— 因此数字和记录食物时完全一致。
List<RecipeSpec> buildRecommended(double budget) {
  final double b = budget <= 0 ? 1650 : budget;
  RecipeSpec make({
    required String title,
    required String desc,
    required String tag,
    required String cover,
    required int days,
    required List<(String, int, double)> plan, // (关键词, 餐次, 参考克数)
    required double scale,
  }) {
    final List<RecipeItem> items = <RecipeItem>[];
    for (final (String kw, int meal, double gram) in plan) {
      final List<Food> hits = FoodDb.I.search(kw, limit: 1);
      final double g = (gram * scale).clamp(20, 800).toDouble();
      if (hits.isEmpty) {
        items.add(RecipeItem(name: kw, meal: meal, gram: g));
        continue;
      }
      final Food f = hits.first;
      final double factor = g / 100.0;
      items.add(RecipeItem(
        foodId: f.foodId,
        name: f.foodName,
        meal: meal,
        gram: g,
        calorie: f.calorie * factor,
        carb: f.carbohydrate * factor,
        protein: f.protein * factor,
        fat: f.fat * factor,
      ));
    }
    return RecipeSpec(
      cover: cover,
      title: title,
      desc: desc,
      days: days,
      tag: tag,
      items: items,
    );
  }

  // 以 1650 kcal 为基准的克数，其他预算按比例缩放
  double k(double target) => (b / 1650.0).clamp(0.5, 2.0);

  return <RecipeSpec>[
    make(
      title: '均衡三餐（${b.toStringAsFixed(0)} kcal）',
      desc: '早 25% · 午 40% · 晚 35%',
      tag: '均衡',
      cover: _defCover,
      days: 7,
      scale: k(b),
      plan: <(String, int, double)>[
        ('燕麦', 1, 40),
        ('牛奶', 1, 250),
        ('鸡蛋', 1, 50),
        ('米饭', 2, 150),
        ('鸡胸', 2, 120),
        ('西兰花', 2, 150),
        ('红薯', 3, 150),
        ('鲈鱼', 3, 120),
        ('菠菜', 3, 150),
      ],
    ),
    make(
      title: '高蛋白增肌餐',
      desc: '蛋白占比拉高，训练日前后适用',
      tag: '高蛋白',
      cover: _aiCover,
      days: 5,
      scale: k(b) * 0.95,
      plan: <(String, int, double)>[
        ('鸡蛋', 1, 100),
        ('牛奶', 1, 300),
        ('全麦', 1, 80),
        ('鸡胸', 2, 180),
        ('米饭', 2, 120),
        ('西兰花', 2, 120),
        ('牛肉', 3, 150),
        ('红薯', 3, 100),
        ('菠菜', 3, 150),
      ],
    ),
    make(
      title: '低卡轻盈餐',
      desc: '控热量也吃得饱，蔬菜占比更高',
      tag: '低卡',
      cover: _defCover,
      days: 7,
      scale: k(b) * 0.8,
      plan: <(String, int, double)>[
        ('燕麦', 1, 30),
        ('牛奶', 1, 200),
        ('鸡蛋', 1, 50),
        ('米饭', 2, 100),
        ('鸡胸', 2, 120),
        ('西兰花', 2, 200),
        ('豆腐', 3, 150),
        ('菠菜', 3, 200),
        ('红薯', 3, 80),
      ],
    ),
    make(
      title: '轻断食日套餐',
      desc: '热量更集中，适合 16:8 的进食窗口',
      tag: '轻断食',
      cover: _aiCover,
      days: 5,
      scale: k(b) * 1.05,
      plan: <(String, int, double)>[
        ('鸡蛋', 2, 100),
        ('米饭', 2, 180),
        ('鸡胸', 2, 150),
        ('西兰花', 2, 200),
        ('鲈鱼', 3, 150),
        ('红薯', 3, 150),
        ('豆浆', 4, 250),
      ],
    ),
    make(
      title: '快手工作餐',
      desc: '少油少步骤，十五分钟上桌',
      tag: '快手',
      cover: _defCover,
      days: 5,
      scale: k(b),
      plan: <(String, int, double)>[
        ('全麦', 1, 100),
        ('牛奶', 1, 250),
        ('鸡蛋', 1, 50),
        ('米饭', 2, 130),
        ('牛肉', 2, 120),
        ('西兰花', 2, 150),
        ('豆腐', 3, 200),
        ('青菜', 3, 200),
      ],
    ),
  ];
}

/// 食谱卡
class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.spec, required this.onTap});

  final RecipeSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 1.32,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    spec.cover,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primaryWash,
                      child: const Icon(Icons.restaurant_menu,
                          size: 28, color: AppColors.primary),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: PillTag(
                      text: spec.tag,
                      color: AppColors.primary,
                      filled: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  spec.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleSmall.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  spec.desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Text(
                      spec.calorie.toStringAsFixed(0),
                      style: AppTextStyle.label.copyWith(
                        color: AppColors.carb,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      ' kcal',
                      style: AppTextStyle.caption.copyWith(fontSize: 9),
                    ),
                    const Spacer(),
                    Text(
                      '蛋白 ${spec.protein.toStringAsFixed(0)}g',
                      style: AppTextStyle.caption.copyWith(
                        fontSize: 9,
                        color: AppColors.protein,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${spec.days}天',
                      style: AppTextStyle.caption.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 食谱详情 —— 查看整套食谱的每一餐与营养，可保存为「我的食谱」
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({super.key, required this.spec, this.savable = true});

  final RecipeSpec spec;
  final bool savable;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final RecipeSpec sp = widget.spec;
    await LocalRepository.I.saveRecipe(Recipe(
      name: sp.title,
      desc: sp.desc,
      coverAsset: sp.cover,
      days: sp.days,
      items: sp.items,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('已保存到「我的食谱」'),
        duration: Duration(seconds: 2),
      ));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final RecipeSpec sp = widget.spec;
    final Map<int, List<RecipeItem>> byMeal = <int, List<RecipeItem>>{};
    for (final RecipeItem it in sp.items) {
      byMeal.putIfAbsent(it.meal, () => <RecipeItem>[]).add(it);
    }
    const Map<int, String> mealNames = <int, String>{
      1: '早餐',
      2: '午餐',
      3: '晚餐',
      4: '加餐',
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('食谱详情'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 2.2,
              child: Image.asset(sp.cover,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                        color: AppColors.primaryWash,
                        child: const Icon(Icons.restaurant_menu,
                            size: 36, color: AppColors.primary),
                      )),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(sp.title,
                    style: AppTextStyle.titleMedium.copyWith(fontSize: 17)),
              ),
              PillTag(text: sp.tag, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 4),
          Text(sp.desc,
              style: AppTextStyle.caption.copyWith(fontSize: 11)),
          const SizedBox(height: 14),

          // 营养总览
          AppCard(
            child: Row(
              children: <Widget>[
                _metric('热量', sp.calorie.toStringAsFixed(0), 'kcal',
                    AppColors.carb),
                _div(),
                _metric('碳水', sp.carb.toStringAsFixed(0), 'g', AppColors.carb),
                _div(),
                _metric('蛋白', sp.protein.toStringAsFixed(0), 'g',
                    AppColors.protein),
                _div(),
                _metric('脂肪', sp.fat.toStringAsFixed(0), 'g', AppColors.fat),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 每餐明细
          for (final int meal in <int>[1, 2, 3, 4])
            if (byMeal[meal] != null) ...<Widget>[
              SectionTitle(
                title: mealNames[meal] ?? '其他',
                action:
                    '${byMeal[meal]!.fold<double>(0, (double a, RecipeItem b) => a + b.calorie).toStringAsFixed(0)} kcal',
              ),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  children: <Widget>[
                    for (final RecipeItem it in byMeal[meal]!)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(it.name,
                                  style: AppTextStyle.bodyMedium
                                      .copyWith(fontSize: 12.5)),
                            ),
                            Text('${it.gram.toStringAsFixed(0)}g',
                                style: AppTextStyle.caption
                                    .copyWith(fontSize: 10)),
                            const SizedBox(width: 10),
                            Text('${it.calorie.toStringAsFixed(0)} kcal',
                                style: AppTextStyle.caption.copyWith(
                                  fontSize: 10.5,
                                  color: AppColors.primaryDeep,
                                  fontWeight: FontWeight.w600,
                                )),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

          if (widget.savable) ...<Widget>[
            GreenButton(
              text: _saving ? '保存中…' : '保存到我的食谱',
              onTap: _saving ? null : _save,
            ),
            const SizedBox(height: 10),
          ],
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.info_outline,
                    size: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '这套食谱按你的每日预算（${sp.calorie.toStringAsFixed(0)} kcal）'
                    '从内置食物库组合，克数与营养都是现算的；'
                    '保存后会出现在「我的食谱」，可随时删除。',
                    style: AppTextStyle.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.65,
                      color: AppColors.textSecondary,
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

  Widget _metric(String label, String value, String unit, Color color) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(value,
                  style: AppTextStyle.titleSmall.copyWith(
                    fontSize: 15,
                    color: color,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(width: 2),
              Text(unit,
                  style: AppTextStyle.caption.copyWith(fontSize: 8.5)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyle.caption.copyWith(fontSize: 9.5)),
        ],
      ),
    );
  }

  Widget _div() => Container(width: 1, height: 22, color: AppColors.divider);
}
