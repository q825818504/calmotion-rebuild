import 'package:flutter/foundation.dart';

import '../bean/Diary.dart';
import '../bean/Profile.dart';
import '../bean/Recipe.dart';
import '../bean/body_data.dart';
import 'json_safe.dart';
import 'local_store.dart';
import '../bean/food.dart';
import '../bean/sport.dart';
import '../bean/body_plan.dart';

/// 本地数据仓库 —— 本地无限制版的核心。
///
/// 取代原工程向后端 `fitnessApi/*` 拉取的全部读写：
/// 饮食、运动、饮水、断食、体重体成分、档案，全部落在设备本地。
class LocalRepository {
  LocalRepository._();

  static final LocalRepository I = LocalRepository._();

  LocalStore get _s => LocalStore.I;

  // ── 命名空间 ────────────────────────────────────────────────
  static const String _diary = 'diary'; // _diary.<yyyy-MM-dd>
  static const String _water = 'water'; // _water.<yyyy-MM-dd>
  static const String _fasting = 'fasting';
  static const String _profile = 'profile';
  static const String _body = 'body';

  static String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  // ── 档案 ────────────────────────────────────────────────────

  Profile loadProfile() {
    final Map<String, dynamic> j = _s.readMap(_profile);
    if (j.isEmpty) {
      final Profile p =
          Profile(createdAt: DateTime.now().millisecondsSinceEpoch);
      saveProfile(p);
      return p;
    }
    return Profile.fromJson(j);
  }

  Future<void> saveProfile(Profile p) => _s.writeMap(_profile, p.toJson());

  // ── 饮食 / 运动记录 ─────────────────────────────────────────

  List<DiaryItem> recordsOf(DateTime day) =>
      _s.readList(_diary, dateKey(day)).map(DiaryItem.fromJson).toList()
        ..sort((DiaryItem a, DiaryItem b) => a.eatTime.compareTo(b.eatTime));

  List<DiaryItem> foodOf(DateTime day) =>
      recordsOf(day).where((DiaryItem e) => !e.isSport).toList();

  List<DiaryItem> sportOf(DateTime day) =>
      recordsOf(day).where((DiaryItem e) => e.isSport).toList();

  Future<DiaryItem> addRecord(DiaryItem item) async {
    final String key = dateKey(
      DateTime.tryParse(
              item.eatTime.length > 10 ? item.eatTime.substring(0, 10) : '') ??
          DateTime.now(),
    );
    // 统一以「记录所属日期」为准，避免跨日错位
    final DateTime day = _dayOfItem(item);
    final String dk = dateKey(day);
    final List<Map<String, dynamic>> list = _s.readList(_diary, dk);
    final int id = item.id != 0
        ? item.id
        : DateTime.now().microsecondsSinceEpoch.remainder(1 << 31);
    final DiaryItem saved = DiaryItem(
      id: id,
      diaryId: item.diaryId,
      foodId: item.foodId,
      foodName: item.foodName,
      foodPic: item.foodPic,
      brand: item.brand,
      periodType: item.periodType,
      calorie: item.calorie,
      carbohydrate: item.carbohydrate,
      protein: item.protein,
      fat: item.fat,
      fiber: item.fiber,
      sodium: item.sodium,
      calcium: item.calcium,
      iron: item.iron,
      cholesterol: item.cholesterol,
      heft: item.heft,
      heftUnit: item.heftUnit,
      gram: item.gram,
      eatTime: item.eatTime.isEmpty ? _nowHm() : item.eatTime,
      sportId: item.sportId,
      sportMinutes: item.sportMinutes,
      isSport: item.isSport,
      isCustom: item.isCustom,
    );
    list.add(saved.toJson());
    await _s.writeList(_diary, list, dk);
    // ignore: unused_local_variable
    final String _ = key;
    return saved;
  }

  Future<void> removeRecord(DateTime day, int id) async {
    final String dk = dateKey(day);
    final List<Map<String, dynamic>> list = _s.readList(_diary, dk)
      ..removeWhere((Map<String, dynamic> e) => e.intOf('id') == id);
    if (list.isEmpty) {
      // 当天已无记录：连同键一起清掉，避免 recordedDates 虚高
      await _s.remove(_diary, dk);
      return;
    }
    await _s.writeList(_diary, list, dk);
  }

  Future<void> updateRecord(DateTime day, DiaryItem item) async {
    final String dk = dateKey(day);
    final List<Map<String, dynamic>> list = _s.readList(_diary, dk);
    for (int i = 0; i < list.length; i++) {
      if (list[i].intOf('id') == item.id) {
        list[i] = item.toJson();
        break;
      }
    }
    await _s.writeList(_diary, list, dk);
  }

  DateTime _dayOfItem(DiaryItem item) {
    if (item.eatTime.length >= 10) {
      final DateTime? d = DateTime.tryParse(item.eatTime.substring(0, 10));
      if (d != null) return d;
    }
    return DateTime.now();
  }

  String _nowHm() {
    final DateTime n = DateTime.now();
    return '${n.hour.toString().padLeft(2, '0')}:'
        '${n.minute.toString().padLeft(2, '0')}';
  }

  /// 有记录的全部日期（倒序）
  ///
  /// 直接由 `diary.*` 键推导，而不是读 `meta.dates` 索引 ——
  /// 索引会因删除/恢复备份而与实际数据不一致。
  List<String> recordedDates() {
    const int prefixLen = 6; // 'diary.'
    final List<String> dates = <String>[];
    for (final String k in _s.keys) {
      if (k.startsWith('diary.') && k.length > prefixLen) {
        dates.add(k.substring(prefixLen));
      }
    }
    dates.sort((String a, String b) => b.compareTo(a));
    return dates;
  }

  /// 连续记录天数（含今天或昨天起算）
  int streakDays() {
    final Set<String> set = recordedDates().toSet();
    int streak = 0;
    DateTime cursor = DateTime.now();
    if (!set.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!set.contains(dateKey(cursor))) return 0;
    }
    while (set.contains(dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // ── 饮水 ────────────────────────────────────────────────────

  double waterOf(DateTime day) {
    final Map<String, dynamic> j = _s.readMap(_water, dateKey(day));
    final dynamic v = j['ml'];
    return v is num ? v.toDouble() : 0;
  }

  Future<double> addWater(DateTime day, double ml) async {
    final double next = (waterOf(day) + ml).clamp(0, 20000).toDouble();
    await _s.writeMap(_water, <String, dynamic>{'ml': next}, dateKey(day));
    return next;
  }

  Future<void> setWater(DateTime day, double ml) =>
      _s.writeMap(_water, <String, dynamic>{'ml': ml}, dateKey(day));

  // ── 断食 ────────────────────────────────────────────────────

  /// {state: 0/1/2, startAt: millis, planHours: int}
  Map<String, dynamic> fastingState() {
    final Map<String, dynamic> j = _s.readMap(_fasting, 'state');
    if (j.isEmpty) {
      return <String, dynamic>{'state': 0, 'startAt': 0, 'planHours': 16};
    }
    return j;
  }

  Future<void> saveFasting({
    required int state,
    DateTime? startAt,
    required int planHours,
    double lastHours = 0,
  }) async {
    await _s.writeMap(
        _fasting,
        <String, dynamic>{
          'state': state,
          'startAt': startAt?.millisecondsSinceEpoch ?? 0,
          'planHours': planHours,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        },
        'state');
    if (lastHours > 0) {
      // 同一天多次断食要累加，不能覆盖（原先第二次会把第一次顶掉）
      final DateTime today = DateTime.now();
      final double prev = fastingHoursOf(today);
      await _s.writeMap(
        _fasting,
        <String, dynamic>{'hours': prev + lastHours},
        dateKey(today),
      );
    }
  }

  double fastingHoursOf(DateTime day) {
    final Map<String, dynamic> j = _s.readMap(_fasting, dateKey(day));
    final dynamic v = j['hours'];
    return v is num ? v.toDouble() : 0;
  }

  /// 记录一次完整断食，并按自然日拆分归属
  ///
  /// 例：22:00 → 次日 14:00 的 16 小时断食
  ///     前一天记 2 小时、当天记 14 小时
  /// （若整段落在同一天则直接累加，不做拆分）
  Future<void> addFastingSession(
    DateTime start,
    DateTime end, {
    int planHours = 0,
  }) async {
    if (!end.isAfter(start)) return;
    Duration remain = end.difference(start);
    DateTime cursor = start;
    int guard = 0;
    while (remain > Duration.zero && guard++ < 400) {
      final DateTime dayEnd =
          DateTime(cursor.year, cursor.month, cursor.day + 1);
      final Duration tillDayEnd = dayEnd.difference(cursor);
      final Duration slice = remain < tillDayEnd ? remain : tillDayEnd;
      final double hours = slice.inSeconds / 3600.0;
      if (hours > 0.001) {
        final double prev = fastingHoursOf(cursor);
        final Map<String, dynamic> entry = <String, dynamic>{
          'hours': prev + hours,
        };
        // 记住当天用的计划，避免以后切换计划把历史判定也改掉
        if (planHours > 0) entry['plan'] = planHours;
        await _s.writeMap(_fasting, entry, dateKey(cursor));
      }
      remain -= slice;
      cursor = dayEnd;
    }
  }

  /// 清空本周断食记录（含当前状态）
  Future<void> clearFastingWeek() async {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    for (int i = 0; i < 7; i++) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      await _s.remove(_fasting, dateKey(d));
    }
    await _s.remove(_fasting, 'state');
  }

  /// 某天断食时使用的目标小时数（未记录时返回 0）
  int fastingPlanOf(DateTime day) {
    final Map<String, dynamic> j = _s.readMap(_fasting, dateKey(day));
    final dynamic v = j['plan'];
    return v is num ? v.toInt() : 0;
  }

  /// 断食历史（按日期倒序）。只包含真正有小时数的日期。
  List<FastingHistoryEntry> fastingHistory({int limit = 400}) {
    final List<FastingHistoryEntry> out = <FastingHistoryEntry>[];
    for (final String k in _s.keys) {
      if (!k.startsWith('fasting.')) continue;
      final String tail = k.substring('fasting.'.length);
      if (tail == 'state' || tail.isEmpty) continue;
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(tail)) continue;
      final Map<String, dynamic> j = _s.readMap(_fasting, tail);
      final dynamic h = j['hours'];
      final double hours = h is num ? h.toDouble() : 0;
      if (hours <= 0) continue;
      final dynamic pl = j['plan'];
      out.add(FastingHistoryEntry(
        date: tail,
        hours: hours,
        plan: pl is num ? pl.toInt() : 0,
      ));
    }
    out.sort((FastingHistoryEntry a, FastingHistoryEntry b) =>
        b.date.compareTo(a.date));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  /// 清空某一天的断食记录
  Future<void> removeFastingDay(String date) async {
    await _s.remove(_fasting, date);
  }

  /// 本周每日的目标小时数（0 表示当天没记录）
  List<int> fastingWeekPlans() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    return List<int>.generate(7, (int i) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      return fastingPlanOf(d);
    });
  }

  /// 本周每日断食小时
  List<double> fastingWeek() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    return List<double>.generate(7, (int i) {
      return fastingHoursOf(monday.add(Duration(days: i)));
    });
  }

  // ── 身体数据 ────────────────────────────────────────────────

  List<BodyData> bodyRecords() => _s
      .readList(_body, 'records')
      .map(BodyData.fromJson)
      .toList()
    ..sort((BodyData a, BodyData b) => a.recordDate.compareTo(b.recordDate));

  Future<void> addBodyRecord(BodyData d) async {
    final List<Map<String, dynamic>> list = _s.readList(_body, 'records');
    // 同一天只保留一条
    list.removeWhere(
        (Map<String, dynamic> e) => e['recordDate'] == d.recordDate);
    list.add(d.toJson());
    await _s.writeList(_body, list, 'records');
  }

  /// 删除某一天的体重记录
  Future<void> removeBodyRecord(String recordDate) async {
    final List<Map<String, dynamic>> list = _s.readList(_body, 'records')
      ..removeWhere((Map<String, dynamic> e) => e['recordDate'] == recordDate);
    if (list.isEmpty) {
      await _s.remove(_body, 'records');
      return;
    }
    await _s.writeList(_body, list, 'records');
  }

  BodyData? latestBody() {
    final List<BodyData> l = bodyRecords();
    return l.isEmpty ? null : l.last;
  }

  // ── 报告聚合 ────────────────────────────────────────────────

  /// 最近 [days] 天每日摄入热量（按时间正序，末位为今天）
  List<double> dailyCalories({int days = 7, DateTime? end}) {
    final DateTime e = end ?? DateTime.now();
    return List<double>.generate(days, (int i) {
      final DateTime d = e.subtract(Duration(days: days - 1 - i));
      return foodOf(d)
          .fold<double>(0, (double p, DiaryItem x) => p + x.calorie);
    });
  }

  /// 最近 [days] 天每日运动消耗
  List<double> dailyBurns({int days = 7, DateTime? end}) {
    final DateTime e = end ?? DateTime.now();
    return List<double>.generate(days, (int i) {
      final DateTime d = e.subtract(Duration(days: days - 1 - i));
      return sportOf(d)
          .fold<double>(0, (double p, DiaryItem x) => p + x.calorie);
    });
  }

  /// 本周（周一 ~ 周日）每日摄入，未到的日子为 0
  List<double> weekCalories() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    return List<double>.generate(7, (int i) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      return foodOf(d)
          .fold<double>(0, (double p, DiaryItem x) => p + x.calorie);
    });
  }

  /// 本周每日运动消耗
  List<double> weekBurns() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    return List<double>.generate(7, (int i) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      return sportOf(d)
          .fold<double>(0, (double p, DiaryItem x) => p + x.calorie);
    });
  }

  /// 本月每日摄入（长度 = 当月天数）
  List<double> monthCalories() {
    final DateTime now = DateTime.now();
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return List<double>.generate(daysInMonth, (int i) {
      final DateTime d = DateTime(now.year, now.month, i + 1);
      return foodOf(d)
          .fold<double>(0, (double p, DiaryItem x) => p + x.calorie);
    });
  }

  /// 最近 [days] 天每日饮水（ml，时间正序，末位为今天）
  List<double> dailyWater({int days = 7, DateTime? end}) {
    final DateTime e = end ?? DateTime.now();
    return List<double>.generate(days, (int i) {
      final DateTime d = e.subtract(Duration(days: days - 1 - i));
      return waterOf(d);
    });
  }

  /// 本周（周一 ~ 周日）每日饮水
  List<double> weekWater() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    return List<double>.generate(7, (int i) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      return waterOf(d);
    });
  }

  /// 达标天数（摄入 > 0 且不超过预算）
  int achievedDays(List<double> values, double budget) => values
      .where((double v) => v > 0 && (budget <= 0 || v <= budget * 1.05))
      .length;

  /// 记录天数（有摄入的日子）
  int recordedDays(List<double> values) =>
      values.where((double v) => v > 0).length;

  /// 日记数量（供徽章统计）
  int notesCount() => _s.readList('note', 'list').length;

  // ── 身体目标计划 ────────────────────────────────────────────

  static const String _planKey = 'plan';

  BodyPlan? bodyPlan() {
    final Map<String, dynamic> j = _s.readMap(_body, _planKey);
    if (j.isEmpty) return null;
    return BodyPlan.fromJson(j);
  }

  Future<void> saveBodyPlan(BodyPlan p) async {
    await _s.writeMap(_body, p.toJson(), _planKey);
  }

  Future<void> removeBodyPlan() async => _s.remove(_body, _planKey);

  /// 目标进度 0~1（起始 → 目标，按当前体重）
  double planProgress(BodyPlan p) {
    final double total = p.targetWeight - p.startWeight;
    if (total.abs() < 0.01) return p.isFinished ? 1 : 0;
    final double done = p.currentWeight - p.startWeight;
    return (done / total).clamp(0.0, 1.0);
  }

  // ── 自定义运动 ──────────────────────────────────────────────

  static const String _sportScope = 'sport';
  static const int customSportIdBase = 900000;

  /// 自定义运动。`Sport.calorie` 字段在这里存 **MET 值**，
  /// `sportLabels` 存分类（有氧 / 力量 / 柔韧 / 其他）。
  List<Sport> customSports() => _s
      .readList(_sportScope, 'custom')
      .map(Sport.fromJson)
      .toList();

  Future<Sport> saveCustomSport(Sport sp) async {
    final List<Map<String, dynamic>> list =
        _s.readList(_sportScope, 'custom');
    int id = sp.sportId;
    if (id < customSportIdBase) {
      id = customSportIdBase +
          DateTime.now().millisecondsSinceEpoch.remainder(99999);
    }
    final Sport saved = Sport(
      sportId: id,
      sportName: sp.sportName,
      sportPic: sp.sportPic,
      calorie: sp.calorie,
      sportUnit: sp.sportUnit.isEmpty ? '分钟' : sp.sportUnit,
      isCustom: true,
      sportLabels: sp.sportLabels,
    );
    list.removeWhere((Map<String, dynamic> e) => e.intOf('sportId') == id);
    list.add(saved.toJson());
    await _s.writeList(_sportScope, list, 'custom');
    return saved;
  }

  Future<void> removeCustomSport(int id) async {
    final List<Map<String, dynamic>> list = _s
        .readList(_sportScope, 'custom')
        ..removeWhere((Map<String, dynamic> e) => e.intOf('sportId') == id);
    if (list.isEmpty) {
      await _s.remove(_sportScope, 'custom');
      return;
    }
    await _s.writeList(_sportScope, list, 'custom');
  }

  // ── 自定义食物 ──────────────────────────────────────────────

  static const String _foodScope = 'food';

  /// 自定义食物的 id 从 900000 起，避免与内置（1~154）冲突
  static const int customFoodIdBase = 900000;

  List<Food> customFoods() => _s
      .readList(_foodScope, 'custom')
      .map(Food.fromJson)
      .toList();

  /// 新建或更新一条自定义食物，返回落库后的对象
  Future<Food> saveCustomFood(Food f) async {
    final List<Map<String, dynamic>> list =
        _s.readList(_foodScope, 'custom');
    int id = f.foodId;
    if (id < customFoodIdBase) {
      id = customFoodIdBase +
          DateTime.now().millisecondsSinceEpoch.remainder(99999);
    }
    final Food saved = Food(
      foodId: id,
      foodName: f.foodName,
      foodPic: f.foodPic,
      brand: f.brand,
      foodType: f.foodType,
      calorie: f.calorie,
      carbohydrate: f.carbohydrate,
      protein: f.protein,
      fat: f.fat,
      fiber: f.fiber,
      sodium: f.sodium,
      calcium: f.calcium,
      iron: f.iron,
      cholesterol: f.cholesterol,
      foodScore: f.foodScore,
      isCustom: true,
      isCollect: f.isCollect,
      unit: f.unit,
      unitGram: f.unitGram,
    );
    list.removeWhere((Map<String, dynamic> e) => e.intOf('foodId') == id);
    list.add(saved.toJson());
    await _s.writeList(_foodScope, list, 'custom');
    return saved;
  }

  Future<void> removeCustomFood(int foodId) async {
    final List<Map<String, dynamic>> list = _s
        .readList(_foodScope, 'custom')
        ..removeWhere((Map<String, dynamic> e) => e.intOf('foodId') == foodId);
    if (list.isEmpty) {
      await _s.remove(_foodScope, 'custom');
      return;
    }
    await _s.writeList(_foodScope, list, 'custom');
  }

  // ── 食物收藏 ────────────────────────────────────────────────

  static const String _collect = 'food';

  /// 收藏的食物 id（按收藏时间倒序，最新的在前）
  List<int> collectedFoodIds() => _s
      .readList(_collect, 'collect')
      .map((Map<String, dynamic> e) => e.intOf('id'))
      .where((int id) => id > 0)
      .toList();

  bool isFoodCollected(int foodId) => collectedFoodIds().contains(foodId);

  /// 切换收藏，返回切换后的状态
  Future<bool> toggleFoodCollect(int foodId) async {
    if (foodId <= 0) return false;
    final List<Map<String, dynamic>> list = _s.readList(_collect, 'collect');
    final int before = list.length;
    list.removeWhere((Map<String, dynamic> e) => e.intOf('id') == foodId);
    final bool removed = list.length != before;
    if (!removed) {
      // 新收藏放到最前
      list.insert(0, <String, dynamic>{
        'id': foodId,
        'at': DateTime.now().millisecondsSinceEpoch,
      });
    }
    if (list.isEmpty) {
      await _s.remove(_collect, 'collect');
    } else {
      await _s.writeList(_collect, list, 'collect');
    }
    return !removed;
  }

  // ── 食谱 ────────────────────────────────────────────────────

  static const String _recipe = 'recipe';

  List<Recipe> recipes() =>
      _s.readList(_recipe, 'list').map(Recipe.fromJson).toList()
        ..sort((Recipe a, Recipe b) => b.createdAt.compareTo(a.createdAt));

  Future<Recipe> saveRecipe(Recipe r) async {
    final List<Map<String, dynamic>> list = _s.readList(_recipe, 'list');
    int id = r.id;
    if (id == 0) {
      int max = 0;
      for (final Map<String, dynamic> e in list) {
        final int v = e.intOf('id');
        if (v > max) max = v;
      }
      id = max + 1;
    }
    final Recipe saved = Recipe(
      id: id,
      name: r.name,
      desc: r.desc,
      coverAsset: r.coverAsset,
      days: r.days,
      items: r.items,
      createdAt: r.createdAt == 0
          ? DateTime.now().millisecondsSinceEpoch
          : r.createdAt,
    );
    list.removeWhere((Map<String, dynamic> e) => e.intOf('id') == id);
    list.add(saved.toJson());
    await _s.writeList(_recipe, list, 'list');
    return saved;
  }

  Future<void> removeRecipe(int id) async {
    final List<Map<String, dynamic>> list = _s.readList(_recipe, 'list')
      ..removeWhere((Map<String, dynamic> e) => e.intOf('id') == id);
    if (list.isEmpty) {
      await _s.remove(_recipe, 'list');
      return;
    }
    await _s.writeList(_recipe, list, 'list');
  }

  // ── 维护 ────────────────────────────────────────────────────

  /// 清除全部本地数据
  Future<void> wipeAll() => _s.clearAll();

  /// 数据规模（调试用）
  @protected
  int get storageKeys => _s.keyCount;
}

/// 一条断食历史
class FastingHistoryEntry {
  const FastingHistoryEntry({
    required this.date,
    required this.hours,
    this.plan = 0,
  });

  final String date;
  final double hours;

  /// 当天使用的目标小时数（0 表示未记录，按当前计划判定）
  final int plan;

  bool achieved(int fallbackPlan) {
    final int target = plan > 0 ? plan : fallbackPlan;
    return target > 0 && hours >= target;
  }

  String get monthDay {
    final List<String> p = date.split('-');
    return p.length == 3 ? '${p[1]}-${p[2]}' : date;
  }
}
