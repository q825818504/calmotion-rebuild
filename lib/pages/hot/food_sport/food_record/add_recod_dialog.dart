import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../constant/app_colors.dart';
import '../../../../constant/text_style.dart';
import '../../../../view_model/hot_model.dart';
import '../../../../widget/app_card.dart';

/// 食物记录底部弹窗 — 对应原工程
/// `lib/pages/hot/food_sport/food_record/add_recod_dialog.dart`。
///
/// 调用点：`frag_hot.dart` 饮食分区行尾「＋」
/// `await showFoodRecordDialog(context, period: p.type);`
///
/// `period` 与接口字段 `foodPeriodType` 一致：
/// 1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐。
Future<void> showFoodRecordDialog(
  BuildContext context, {
  required int period,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim,
    builder: (BuildContext _) => _FoodRecordSheet(period: period),
  );
}

/// 占位食物条目（真实工程由 `fitnessApi/food/search` 返回，这里给离线示例库）
class _FoodEntry {
  const _FoodEntry({
    required this.name,
    required this.gram,
    required this.kcal,
    this.favorite = false,
    this.custom = false,
  });

  final String name;
  final int gram;
  final int kcal;
  final bool favorite;
  final bool custom;
}

class _FoodRecordSheet extends StatefulWidget {
  const _FoodRecordSheet({required this.period});

  final int period;

  @override
  State<_FoodRecordSheet> createState() => _FoodRecordSheetState();
}

class _FoodRecordSheetState extends State<_FoodRecordSheet> {
  /// 三个分区的示例库：最近（全部）/ 收藏 / 自定义
  static const List<_FoodEntry> _library = <_FoodEntry>[
    _FoodEntry(name: '燕麦牛奶', gram: 250, kcal: 180, favorite: true),
    _FoodEntry(name: '鸡胸肉沙拉', gram: 200, kcal: 260, favorite: true),
    _FoodEntry(name: '杂粮饭', gram: 150, kcal: 210),
    _FoodEntry(name: '水煮蛋', gram: 60, kcal: 78, favorite: true),
    _FoodEntry(name: '全麦面包', gram: 60, kcal: 158),
    _FoodEntry(name: '无糖酸奶', gram: 150, kcal: 92, favorite: true),
    _FoodEntry(name: '清蒸鲈鱼', gram: 180, kcal: 165),
    _FoodEntry(name: '西兰花', gram: 200, kcal: 44),
    _FoodEntry(name: '自制无糖豆浆', gram: 250, kcal: 60, custom: true),
    _FoodEntry(name: '藜麦鸡胸饭', gram: 320, kcal: 420, custom: true),
  ];

  static const List<String> _tabs = <String>['最近', '收藏', '自定义'];

  final TextEditingController _search = TextEditingController();

  int _tab = 0;
  String _keyword = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _periodName {
    switch (widget.period) {
      case 1:
        return '早餐';
      case 2:
        return '午餐';
      case 3:
        return '晚餐';
      case 4:
        return '加餐';
      default:
        return '饮食';
    }
  }

  List<_FoodEntry> get _visible {
    final String keyword = _keyword.trim();
    return _library.where((_FoodEntry food) {
      if (_tab == 0 && food.custom) return false;
      if (_tab == 1 && !food.favorite) return false;
      if (_tab == 2 && !food.custom) return false;
      if (keyword.isEmpty) return true;
      return food.name.contains(keyword);
    }).toList();
  }

  /// 记录一条食物：先把弹窗关掉，再异步提交，避免网络等待阻塞交互。
  void _submit(_FoodEntry food) {
    final HotModel model = context.read<HotModel>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    model
        .addFoodRecord(
          foodId: food.name.hashCode & 0x7fffffff,
          foodName: food.name,
          heft: 1,
          period: widget.period,
          calorie: food.kcal.toDouble(),
          gram: food.gram.toDouble(),
        )
        .ignore();
    _toast(messenger, '已添加');
  }

  void _openCustomFood() {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    _toast(messenger, '自定义食物需在 我的-自定义食物 中管理', ms: 2200);
  }

  void _toast(ScaffoldMessengerState messenger, String text, {int ms = 1600}) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text,
              style: AppTextStyle.bodyMedium.copyWith(color: Colors.white)),
          backgroundColor: AppColors.primaryDeep,
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: ms),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final double sheetHeight = MediaQuery.sizeOf(context).height * 0.78;
    final List<_FoodEntry> list = _visible;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: <Widget>[
          const _HandleBar(),
          _buildHeader(context),
          const SizedBox(height: 2),
          _buildSearch(),
          _buildTabs(),
          Expanded(
            child: list.isEmpty
                ? const EmptyView(
                    asset: 'assets/images/3.0x/food_empty.png',
                    text: '没有找到相关食物',
                    height: 200,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (BuildContext _, int index) =>
                        _FoodRow(food: list[index], onAdd: _submit),
                  ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: GreenButton(text: '创建自定义食物', onTap: _openCustomFood),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 10, 8),
      child: Row(
        children: <Widget>[
          Text('记录食物', style: AppTextStyle.titleMedium),
          const SizedBox(width: 8),
          PillTag(text: _periodName, filled: true),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.search, size: 18, color: AppColors.textHint),
            const SizedBox(width: 6),
            Expanded(
              child: TextField(
                controller: _search,
                onChanged: (String value) => setState(() => _keyword = value),
                textInputAction: TextInputAction.search,
                style: AppTextStyle.bodyMedium,
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: '搜索食物名称',
                  hintStyle: AppTextStyle.bodyMedium.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ),
            ),
            if (_keyword.isNotEmpty)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _search.clear();
                  setState(() => _keyword = '');
                },
                child: const Icon(
                  Icons.cancel,
                  size: 15,
                  color: AppColors.textHint,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _tab = i),
                child: PillTag(
                  text: _tabs[i],
                  filled: _tab == i,
                  icon: i == 0
                      ? Icons.history
                      : (i == 1
                          ? Icons.star_border_rounded
                          : Icons.edit_outlined),
                ),
              ),
            ),
          const Spacer(),
          Text('共 ${_visible.length} 项', style: AppTextStyle.caption),
        ],
      ),
    );
  }
}

/// 顶部把手条
class _HandleBar extends StatelessWidget {
  const _HandleBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.dividerDark,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// 单行食物：占位缩略图 + 名称 + 克数热量 + 加号
class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.food, required this.onAdd});

  final _FoodEntry food;
  final ValueChanged<_FoodEntry> onAdd;

  @override
  Widget build(BuildContext context) {
    final String initial = food.name.isEmpty ? '?' : food.name.substring(0, 1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primaryPale),
            ),
            child: Text(
              initial,
              style: AppTextStyle.titleSmall.copyWith(
                color: AppColors.primaryDeep,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        food.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.bodyLarge.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (food.favorite) ...<Widget>[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: AppColors.carb,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${food.gram}g · ${food.kcal} kcal',
                  style: AppTextStyle.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onAdd(food),
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primaryWash,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 19,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
