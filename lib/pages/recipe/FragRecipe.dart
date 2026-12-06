import 'package:flutter/material.dart';

import '../../bean/Recipe.dart';
import '../../local/local_repository.dart';
import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../widget/app_card.dart';
import '../../bean/food.dart';
import '../../local/food_db.dart';

/// 食谱 — 对应原工程 `lib/pages/recipe/FragRecipe.dart`。
///
/// 三段式：
/// - `食谱推荐`：搜索 + 筛选 chips + 双列食谱卡
/// - `我的食谱`：空态 + 创建入口
/// - `AI 定制`：能力说明 + 免责声明 + 生成按钮
class RecipeFragment extends StatefulWidget {
  const RecipeFragment({super.key});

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

  int _tab = 0;

  final LocalRepository _repo = LocalRepository.I;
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
    final List<_RecipeSpec> list = _kRecipes.where((_RecipeSpec e) {
      final bool byTag = _filter == '全部' || e.tag == _filter;
      final bool byKey = _keyword.isEmpty || e.title.contains(_keyword);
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
              onTap: () => _toast('食谱详情开发中'),
            ),
          ),
      ],
    );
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
        GreenButton(text: '生成 AI 食谱', onTap: () => _toast('AI 食谱生成开发中')),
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

/// 食谱数据（占位）
class _RecipeSpec {
  const _RecipeSpec({
    required this.cover,
    required this.title,
    required this.desc,
    required this.kcal,
    required this.protein,
    required this.days,
    required this.tag,
  });

  final String cover;
  final String title;
  final String desc;
  final int kcal;
  final int protein;
  final int days;
  final String tag;
}

const String _aiCover = 'assets/images/3.0x/jk_recipe_ai_pic.png';
const String _defCover = 'assets/images/3.0x/recipe_create_default.png';

const List<_RecipeSpec> _kRecipes = <_RecipeSpec>[
  _RecipeSpec(
      cover: _aiCover,
      title: '轻断食 5:2 清爽套餐',
      desc: '每周两天低热量，其余正常吃',
      kcal: 1280,
      protein: 86,
      days: 7,
      tag: '轻断食'),
  _RecipeSpec(
      cover: _defCover,
      title: '高蛋白增肌三日餐',
      desc: '训练日前后补充优质蛋白',
      kcal: 2100,
      protein: 158,
      days: 3,
      tag: '高蛋白'),
  _RecipeSpec(
      cover: _defCover,
      title: '低卡轻盈七日餐',
      desc: '控热量也吃得饱的中式搭配',
      kcal: 1150,
      protein: 92,
      days: 7,
      tag: '低卡'),
  _RecipeSpec(
      cover: _aiCover,
      title: '16:8 轻断食入门',
      desc: '八小时进食窗口，温和起步',
      kcal: 1420,
      protein: 78,
      days: 5,
      tag: '轻断食'),
  _RecipeSpec(
      cover: _defCover,
      title: '增肌期加餐计划',
      desc: '三餐加两次加餐，稳步涨重',
      kcal: 2400,
      protein: 176,
      days: 5,
      tag: '增肌'),
  _RecipeSpec(
      cover: _aiCover,
      title: '均衡低脂工作餐',
      desc: '上班族快手菜，十五分钟上桌',
      kcal: 1600,
      protein: 104,
      days: 5,
      tag: '低卡'),
];

/// 食谱卡
class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.spec, required this.onTap});

  final _RecipeSpec spec;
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
                  Image.asset(spec.cover, fit: BoxFit.cover),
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
                      '${spec.kcal}',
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
                      '蛋白 ${spec.protein}g',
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
