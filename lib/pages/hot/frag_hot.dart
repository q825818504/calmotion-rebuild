import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bean/Diary.dart';
import '../../bean/HomeData.dart';
import '../../constant/app_colors.dart';
import '../../constant/constant.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../view_model/hot_model.dart';
import '../../widget/app_card.dart';
import '../../widget/calorie_ring.dart';
import '../food/page_food_list.dart';
import 'food_sport/food_record/sport_recod_dialog.dart';
import 'page_nutrition_analyse.dart';
import 'report/page_report.dart';

/// 首页（记录）— 对应原工程 `lib/pages/hot/frag_hot.dart`。
///
/// 结构（按 library 表还原）：
/// - `hot/horizon_data_widget.dart` 顶部日期条
/// - `hot/column_bar_view.dart` 热量表盘
/// - `hot/food_sport/content_food_view.dart` 三餐
/// - `hot/food_sport/content_sport_view.dart` 运动
/// - `hot/food_sport/group_drink_view.dart` 饮水
class HotFragment extends StatefulWidget {
  const HotFragment({super.key});

  @override
  State<HotFragment> createState() => _HotFragmentState();
}

class _HotFragmentState extends State<HotFragment>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HotModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final HotModel model = context.watch<HotModel>();
    final HomeData d = model.data;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => model.load(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: <Widget>[
            SliverToBoxAdapter(child: _Header(model: model)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              sliver: SliverToBoxAdapter(
                child: _CalorieCard(data: d, offline: model.offline),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              sliver: SliverToBoxAdapter(
                child: _MacroCard(data: d),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              sliver: SliverToBoxAdapter(
                child: _MealSection(data: d, model: model),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              sliver: SliverToBoxAdapter(
                child: _SportSection(
                  data: d,
                  onDelete: (DiaryItem item) => model.deleteRecord(item.id),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              sliver: SliverToBoxAdapter(
                child: _WaterSection(data: d, onAdd: () => model.addWater(250)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }
}

/// 顶部日期 + 快捷入口
class _Header extends StatelessWidget {
  const _Header({required this.model});

  final HotModel model;

  @override
  Widget build(BuildContext context) {
    final DateTime day = model.day;
    final bool today = model.isToday;
    const List<String> week = <String>['一', '二', '三', '四', '五', '六', '日'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
      child: Row(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () => model.shiftDay(-1),
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 6, top: 4, bottom: 4),
                      child: Icon(Icons.chevron_left,
                          size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                  Text(
                    today ? '今天' : '${day.month}月${day.day}日',
                    style: AppTextStyle.titleLarge,
                  ),
                  GestureDetector(
                    onTap: today ? null : () => model.shiftDay(1),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 6, top: 4, bottom: 4),
                      child: Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: today
                            ? AppColors.textDisabled
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${day.year}年${day.month}月${day.day}日 · 周${week[day.weekday - 1]}',
                style: AppTextStyle.caption,
              ),
            ],
          ),
          const Spacer(),
          _IconEntry(
            icon: Icons.bar_chart_rounded,
            label: '报告',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ReportPage()),
            ),
          ),
          const SizedBox(width: 6),
          _IconEntry(
            icon: Icons.donut_large_rounded,
            label: '分析',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NutritionAnalysePage(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconEntry extends StatelessWidget {
  const _IconEntry({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryWash,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyle.caption.copyWith(
                fontSize: 9,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 热量表盘卡
class _CalorieCard extends StatelessWidget {
  const _CalorieCard({required this.data, required this.offline});

  final HomeData data;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      child: Column(
        children: <Widget>[
          if (offline)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.cloud_off,
                      size: 12, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text('离线演示数据', style: AppTextStyle.caption),
                ],
              ),
            ),
          CalorieRing(
            consumed: data.calorieIn,
            budget: data.calorie,
            burned: data.calorieOut,
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _Metric(
                label: '预算',
                value: data.calorie.toStringAsFixed(0),
                color: AppColors.textSecondary,
              ),
              _Metric(
                label: '已摄入',
                value: data.calorieIn.toStringAsFixed(0),
                color: AppColors.primary,
              ),
              _Metric(
                label: '运动消耗',
                value: data.calorieOut.toStringAsFixed(0),
                color: AppColors.info,
              ),
              _Metric(
                label: '剩余',
                value: data.remaining.toStringAsFixed(0),
                color: AppColors.carb,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style:
                AppTextStyle.numberSmall.copyWith(color: color, fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyle.caption.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}

/// 三大营养素
class _MacroCard extends StatelessWidget {
  const _MacroCard({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(title: '营养素', icon: Icons.pie_chart_outline),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              MacroRing(
                value: data.carbPercent,
                color: AppColors.carb,
                label: '碳水',
                amount: data.carbohydrate,
                plan: data.carbohydratePlan,
              ),
              MacroRing(
                value: data.proteinPercent,
                color: AppColors.protein,
                label: '蛋白质',
                amount: data.protein,
                plan: data.proteinPlan,
              ),
              MacroRing(
                value: data.fatPercent,
                color: AppColors.fat,
                label: '脂肪',
                amount: data.fat,
                plan: data.fatPlan,
              ),
            ],
          ),
          const SizedBox(height: 14),
          NutritionBar(
            label: '膳食纤维',
            value: data.fiber,
            plan: 25,
            color: AppColors.primary,
          ),
          const SizedBox(height: 8),
          NutritionBar(
            label: '钠',
            value: data.sodium,
            plan: 2000,
            color: AppColors.info,
            unit: 'mg',
          ),
        ],
      ),
    );
  }
}

/// 三餐 + 加餐
class _MealSection extends StatelessWidget {
  const _MealSection({required this.data, required this.model});

  final HomeData data;
  final HotModel model;

  static const List<_PeriodSpec> _periods = <_PeriodSpec>[
    _PeriodSpec(
        Constant.periodBreakfast, '早餐', 'eat_breakfast.svg', AppColors.carb),
    _PeriodSpec(
        Constant.periodLunch, '午餐', 'eat_launch.svg', AppColors.primary),
    _PeriodSpec(
        Constant.periodDinner, '晚餐', 'eat_dinner.svg', AppColors.protein),
    _PeriodSpec(Constant.periodSnack, '加餐', 'eat_snack.svg', AppColors.fat),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: '饮食记录',
            icon: Icons.restaurant_outlined,
            action: data.foodList.isEmpty
                ? null
                : '${data.foodList.length} 项 · 长按可编辑',
          ),
          const SizedBox(height: 6),
          for (final _PeriodSpec p in _periods) ...<Widget>[
            _MealRow(
              spec: p,
              items: data.byPeriod(p.type),
              total: data.sumPeriod(p.type),
              onDelete: (DiaryItem item) => model.deleteRecord(item.id),
              onEdit: (DiaryItem item, double v) =>
                  model.updateRecordHeft(item, v),
              onEditTime: (DiaryItem item, String t) =>
                  model.updateRecordTime(item, t),
              onAdd: () async {
                model.selectPeriod(p.type);
                final bool? changed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => FoodListPage(period: p.type),
                  ),
                );
                if (changed == true) await model.load(silent: true);
              },
            ),
            if (p.type != Constant.periodSnack)
              const Divider(height: 20, color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

class _PeriodSpec {
  const _PeriodSpec(this.type, this.name, this.svg, this.color);

  final int type;
  final String name;
  final String svg;
  final Color color;
}

class _MealRow extends StatefulWidget {
  const _MealRow({
    required this.spec,
    required this.items,
    required this.total,
    required this.onAdd,
    required this.onDelete,
    required this.onEdit,
    required this.onEditTime,
  });

  final _PeriodSpec spec;
  final List<DiaryItem> items;
  final double total;
  final VoidCallback onAdd;
  final void Function(DiaryItem) onDelete;
  final void Function(DiaryItem, double) onEdit;
  final void Function(DiaryItem, String) onEditTime;

  @override
  State<_MealRow> createState() => _MealRowState();
}

class _MealRowState extends State<_MealRow> {
  /// 折叠时每个餐次最多展示几条
  static const int _collapsedCount = 3;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final _PeriodSpec spec = widget.spec;
    final List<DiaryItem> items = widget.items;
    final double total = widget.total;

    final bool needFold = items.length > _collapsedCount;
    final List<DiaryItem> shown =
        _expanded || !needFold ? items : items.take(_collapsedCount).toList();
    final int hidden = items.length - shown.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: spec.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                spec.name.characters.first,
                style: AppTextStyle.label.copyWith(
                  color: spec.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(spec.name, style: AppTextStyle.titleSmall),
            const SizedBox(width: 6),
            if (total > 0)
              Text(
                '${total.toStringAsFixed(0)} kcal',
                style: AppTextStyle.caption,
              ),
            if (items.length > 1)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  '${items.length} 项',
                  style: AppTextStyle.caption.copyWith(fontSize: 9.5),
                ),
              ),
            const Spacer(),
            GestureDetector(
              onTap: widget.onAdd,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: spec.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.add, size: 15, color: spec.color),
              ),
            ),
          ],
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 34, top: 6),
            child: Text(
              '还没有记录，点右侧 + 添加',
              style: AppTextStyle.caption.copyWith(fontSize: 11),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(left: 34, top: 8),
            child: Column(
              children: <Widget>[
                for (final DiaryItem item in shown)
                  _FoodTile(
                    item: item,
                    onDelete: () => widget.onDelete(item),
                    onEdit: (double v) => widget.onEdit(item, v),
                    onEditTime: (String t) => widget.onEditTime(item, t),
                  ),
                if (needFold)
                  GestureDetector(
                    onTap: () => setState(() => _expanded = !_expanded),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 4),
                      child: Row(
                        children: <Widget>[
                          Text(
                            _expanded ? '收起' : '展开剩余 $hidden 条',
                            style: AppTextStyle.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            _expanded ? Icons.expand_less : Icons.expand_more,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FoodTile extends StatelessWidget {
  const _FoodTile(
      {required this.item, this.onDelete, this.onEdit, this.onEditTime});

  final DiaryItem item;
  final VoidCallback? onDelete;
  final void Function(double heft)? onEdit;
  final void Function(String hhmm)? onEditTime;

  TimeOfDay _initialTime() {
    final List<String> parts = item.timeText.split(':');
    if (parts.length == 2) {
      return TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 12,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
    return const TimeOfDay(hour: 12, minute: 0);
  }

  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: _initialTime(),
      helpText: '选择记录时刻',
    );
    if (t == null) return;
    onEditTime?.call(
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}',
    );
  }

  /// 长按菜单：编辑份量 / 删除
  Future<void> _showActions(BuildContext context) async {
    final String? action = await showModalBottomSheet<String>(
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
              child: Text(item.displayName, style: AppTextStyle.titleSmall),
            ),
            const Divider(height: 1),
            ListTile(
              dense: true,
              leading: const Icon(Icons.edit_outlined,
                  size: 18, color: AppColors.primary),
              title: Text('修改份量', style: AppTextStyle.bodyMedium),
              subtitle: Text(item.amountText,
                  style: AppTextStyle.caption.copyWith(fontSize: 10)),
              onTap: () => Navigator.of(c).pop('edit'),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.schedule,
                  size: 18, color: AppColors.primary),
              title: Text('修改时间', style: AppTextStyle.bodyMedium),
              subtitle: Text(item.timeText.isEmpty ? '未记录时刻' : item.timeText,
                  style: AppTextStyle.caption.copyWith(fontSize: 10)),
              onTap: () => Navigator.of(c).pop('time'),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.delete_outline,
                  size: 18, color: AppColors.error),
              title: Text('删除这条记录',
                  style:
                      AppTextStyle.bodyMedium.copyWith(color: AppColors.error)),
              onTap: () => Navigator.of(c).pop('delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'edit') {
      await _editHeft(context);
    } else if (action == 'time') {
      await _pickTime(context);
    } else if (action == 'delete') {
      await _confirmDelete(context);
    }
  }

  Future<void> _editHeft(BuildContext context) async {
    final TextEditingController ctrl = TextEditingController(
      text: item.heft.toStringAsFixed(item.heft % 1 == 0 ? 0 : 1),
    );
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('修改份量'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '当前：${item.amountText} · '
              '${item.calorie.toStringAsFixed(0)} kcal',
              style: AppTextStyle.caption,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: ctrl,
                      autofocus: true,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: AppTextStyle.bodyMedium,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(item.heftUnit, style: AppTextStyle.caption),
              ],
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final double v = double.tryParse(ctrl.text.trim()) ?? item.heft;
    if (v <= 0 || v == item.heft) return;
    onEdit?.call(v);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确认删除「${item.displayName}」这条记录吗？'),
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
    if (ok == true) onDelete?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showActions(context),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.foodPic.isEmpty
                  ? Image.asset(
                      'assets/images/food_default.png',
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      item.foodPic,
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/images/food_default.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodyMedium,
                  ),
                  Text(
                    <String>[
                      item.amountText,
                      if (item.timeText.isNotEmpty) item.timeText,
                      if (item.isBackfill) item.dateText,
                    ].join(' · '),
                    style: AppTextStyle.caption,
                  ),
                ],
              ),
            ),
            Text(
              '${item.calorie.toStringAsFixed(0)}',
              style: AppTextStyle.numberSmall.copyWith(fontSize: 14),
            ),
            const SizedBox(width: 2),
            Text('kcal', style: AppTextStyle.caption.copyWith(fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

/// 运动
class _SportSection extends StatelessWidget {
  const _SportSection({required this.data, required this.onDelete});

  final HomeData data;
  final void Function(DiaryItem) onDelete;

  Future<void> _confirm(BuildContext context, DiaryItem item) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('删除运动记录'),
        content: Text('确认删除「${item.displayName}」吗？'),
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
    if (ok == true) onDelete(item);
  }

  @override
  Widget build(BuildContext context) {
    final double total = data.sportList
        .fold<double>(0, (double p, DiaryItem e) => p + e.calorie);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: '运动记录',
            icon: Icons.directions_run,
            action: total > 0 ? '${total.toStringAsFixed(0)} kcal · 添加' : '添加',
            onAction: () => showSportRecordDialog(context),
          ),
          const SizedBox(height: 6),
          if (data.sportList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('今天还没有运动记录哦', style: AppTextStyle.caption),
            )
          else
            for (final DiaryItem e in data.sportList)
              GestureDetector(
                onLongPress: () => _confirm(context, e),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.sports_gymnastics,
                          size: 15, color: AppColors.info),
                      const SizedBox(width: 8),
                      Expanded(
                        child:
                            Text(e.displayName, style: AppTextStyle.bodyMedium),
                      ),
                      Text(
                        '${e.calorie.toStringAsFixed(0)} kcal',
                        style: AppTextStyle.caption,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// 饮水
class _WaterSection extends StatelessWidget {
  const _WaterSection({required this.data, required this.onAdd});

  final HomeData data;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final double plan =
        data.waterIntakePlanDaily <= 0 ? 2000 : data.waterIntakePlanDaily;
    final double p = (data.water / plan).clamp(0.0, 1.0);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: '喝水',
            icon: Icons.water_drop_outlined,
            action: '+250ml',
            onAction: onAdd,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Image.asset('assets/images/3.0x/cup_big.png',
                  width: 34, height: 40, fit: BoxFit.contain),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text.rich(
                      TextSpan(children: <InlineSpan>[
                        TextSpan(
                          text: data.water.toStringAsFixed(0),
                          style:
                              AppTextStyle.numberSmall.copyWith(fontSize: 18),
                        ),
                        TextSpan(
                          text: ' / ${plan.toStringAsFixed(0)} ml',
                          style: AppTextStyle.caption,
                        ),
                      ]),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: p,
                        minHeight: 6,
                        backgroundColor:
                            AppColors.water.withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.water),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 近 7 天饮水迷你柱
          SizedBox(
            height: 44,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(7, (int i) {
                final List<double> week = LocalRepository.I.weekWater();
                final double v = week.length > i ? week[i] : 0;
                final double r = plan <= 0 ? 0 : (v / plan).clamp(0.06, 1.0);
                final bool today = i == DateTime.now().weekday - 1;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        height: 34 * r,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: today
                              ? AppColors.water
                              : AppColors.water.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        const <String>['一', '二', '三', '四', '五', '六', '日'][i],
                        style: AppTextStyle.caption.copyWith(
                          fontSize: 8.5,
                          color: today ? AppColors.water : AppColors.textHint,
                          fontWeight: today ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
