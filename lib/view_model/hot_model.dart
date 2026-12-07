import '../bean/Diary.dart';
import '../bean/HomeData.dart';
import '../bean/Profile.dart';
import '../constant/constant.dart';
import '../local/local_repository.dart';
import '../small_widget/widget_sync.dart';
import 'base_view_model.dart';
import 'page_state.dart';

/// 首页状态 —— 本地无限制版。
///
/// 与原实现的区别：不再调用 `getDiaryByDay` / `addFoodRecord` 等接口，
/// 所有读写都落在 `LocalRepository`；热量预算来自本地档案的 `caloriePlan`。
class HotModel extends BaseViewModel {
  HotModel() : super(tag: 'hot');

  final LocalRepository _repo = LocalRepository.I;

  // 初始为空数据（全 0），不用 demo —— 否则首帧会闪出假热量，
  // 加载失败时还会一直显示 1650 kcal / 860 摄入这类演示值。
  HomeData _data = const HomeData();
  HomeData get data => _data;

  /// 由页面在 profile 变化时注入
  Profile _profile = Profile.empty;
  Profile get profile => _profile;

  bool _offline = false;

  /// 本地版恒为 true（无云端依赖），保留字段仅为兼容旧 UI
  bool get offline => _offline;

  int selectedPeriod = Constant.periodBreakfast;

  /// 最近使用过的食物（本地去重，最多 12 条）
  List<DiaryItem> get recentFoods {
    final Map<String, DiaryItem> map = <String, DiaryItem>{};
    for (int i = 0; i < 30; i++) {
      final DateTime d = day.subtract(Duration(days: i));
      for (final DiaryItem e in _repo.foodOf(d)) {
        map.putIfAbsent(e.foodName, () => e);
        if (map.length >= 12) return map.values.toList();
      }
    }
    return map.values.toList();
  }

  void bindProfile(Profile p) {
    if (_profile == p) return;
    _profile = p;
    // 档案变化（身高/体重/目标/热量预算）立即重算当日聚合
    load(silent: true);
  }

  @override
  void shiftDay(int delta) {
    final DateTime next = day.add(Duration(days: delta));
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    // 不允许翻到未来，也不允许早于应用可用范围的起点
    final DateTime earliest = DateTime(2020, 1, 1);
    if (next.isAfter(today)) {
      day = today;
    } else if (next.isBefore(earliest)) {
      day = earliest;
    } else {
      day = next;
    }
    load();
  }

  /// 从本地重建当日聚合
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      statusOf = status == PageStatus.success
          ? PageStatus.refreshing
          : PageStatus.loading;
    }
    final List<DiaryItem> foods = _repo.foodOf(day);
    final List<DiaryItem> sports = _repo.sportOf(day);
    final double water = _repo.waterOf(day);

    double sumCal(List<DiaryItem> l) =>
        l.fold<double>(0, (double p, DiaryItem e) => p + e.calorie);
    double sumBy(List<DiaryItem> l, double Function(DiaryItem) f) =>
        l.fold<double>(0, (double p, DiaryItem e) => p + f(e));

    final double budget =
        _profile.caloriePlan <= 0 ? 1650 : _profile.caloriePlan;
    final double intake = sumCal(foods);
    final double burn = sumCal(sports);
    final double waterPlan =
        _profile.waterPlan <= 0 ? 2000 : _profile.waterPlan;

    // 营养目标：按热量占比换算克数
    final double carbPlan =
        budget * _profile.carbPercent / Constant.kcalPerGramCarb;
    final double proteinPlan =
        budget * _profile.proteinPercent / Constant.kcalPerGramProtein;
    final double fatPlan =
        budget * _profile.fatPercent / Constant.kcalPerGramFat;

    _data = HomeData(
      calorie: budget,
      calorieIn: intake,
      calorieOut: burn,
      calorieGap: budget + burn - intake,
      carbohydrate: sumBy(foods, (DiaryItem e) => e.carbohydrate),
      protein: sumBy(foods, (DiaryItem e) => e.protein),
      fat: sumBy(foods, (DiaryItem e) => e.fat),
      fiber: sumBy(foods, (DiaryItem e) => e.fiber),
      sodium: sumBy(foods, (DiaryItem e) => e.sodium),
      calcium: sumBy(foods, (DiaryItem e) => e.calcium),
      iron: sumBy(foods, (DiaryItem e) => e.iron),
      cholesterol: sumBy(foods, (DiaryItem e) => e.cholesterol),
      carbohydratePlan: carbPlan,
      proteinPlan: proteinPlan,
      fatPlan: fatPlan,
      water: water,
      waterIntakePlanDaily: waterPlan,
      foodList: foods,
      sportList: sports,
      fastingState: _repo.fastingState()['state'] as int? ?? 0,
      weight: _profile.weight,
      targetWeight: _profile.targetWeight,
    );

    statusOf =
        foods.isEmpty && sports.isEmpty ? PageStatus.empty : PageStatus.success;

    WidgetSync.updateHome(_data);
    safeNotify();
  }

  // ── 写入 ────────────────────────────────────────────────────

  Future<DiaryItem> addFoodRecord({
    required int foodId,
    required String foodName,
    double heft = 1,
    String heftUnit = '份',
    required int period,
    double calorie = 0,
    double carbohydrate = 0,
    double protein = 0,
    double fat = 0,
    double fiber = 0,
    double sodium = 0,
    double calcium = 0,
    double iron = 0,
    double cholesterol = 0,
    double gram = 0,
    String pic = '',
  }) async {
    final DiaryItem item = DiaryItem(
      foodId: foodId,
      foodName: foodName,
      foodPic: pic,
      periodType: period,
      calorie: calorie,
      carbohydrate: carbohydrate,
      protein: protein,
      fat: fat,
      fiber: fiber,
      sodium: sodium,
      calcium: calcium,
      iron: iron,
      cholesterol: cholesterol,
      heft: heft,
      heftUnit: heftUnit,
      gram: gram,
      eatTime: _stamp(period),
    );
    final DiaryItem saved = await _repo.addRecord(item);
    await load(silent: true);
    return saved;
  }

  Future<void> addSportRecord({
    required int sportId,
    required String sportName,
    required int minutes,
    double calorie = 0,
  }) async {
    await _repo.addRecord(DiaryItem(
      sportId: sportId,
      foodName: sportName,
      sportMinutes: minutes,
      calorie: calorie,
      isSport: true,
      periodType: Constant.periodSnack,
      eatTime: _nowHm(),
    ));
    await load(silent: true);
  }

  Future<void> addWater(double ml) async {
    await _repo.addWater(day, ml);
    await load(silent: true);
  }

  Future<void> deleteRecord(int id) async {
    await _repo.removeRecord(day, id);
    await load(silent: true);
  }

  /// 记录所属日期（优先用记录自带的时间戳，避免跨天补记时改错天）
  DateTime _dayOfRecord(DiaryItem item) {
    final List<String> parts = item.eatTime.split(' ');
    if (parts.isNotEmpty) {
      final DateTime? d = DateTime.tryParse(parts.first);
      if (d != null) return d;
    }
    return day;
  }

  /// 修改某条记录的份量：按比例缩放热量与三大营养素
  Future<void> updateRecordHeft(DiaryItem item, double newHeft) async {
    if (item.heft <= 0 || newHeft <= 0) return;
    final double factor = newHeft / item.heft;
    final DiaryItem next = DiaryItem(
      id: item.id,
      diaryId: item.diaryId,
      foodId: item.foodId,
      foodName: item.foodName,
      foodPic: item.foodPic,
      brand: item.brand,
      periodType: item.periodType,
      calorie: item.calorie * factor,
      carbohydrate: item.carbohydrate * factor,
      protein: item.protein * factor,
      fat: item.fat * factor,
      fiber: item.fiber * factor,
      sodium: item.sodium * factor,
      calcium: item.calcium * factor,
      iron: item.iron * factor,
      cholesterol: item.cholesterol * factor,
      heft: newHeft,
      heftUnit: item.heftUnit,
      gram: item.gram * factor,
      eatTime: item.eatTime,
      sportId: item.sportId,
      sportMinutes: item.sportMinutes,
      isSport: item.isSport,
      isCustom: item.isCustom,
    );
    await _repo.updateRecord(_dayOfRecord(item), next);
    await load(silent: true);
  }

  /// 修改某条记录的时刻（补记 / 纠正时间）
  Future<void> updateRecordTime(DiaryItem item, String hhmm) async {
    final List<String> parts = item.eatTime.split(' ');
    final String date = parts.length > 1
        ? parts.first
        : LocalRepository.dateKey(DateTime.now());
    final DiaryItem next = DiaryItem(
      id: item.id,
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
      eatTime: '$date $hhmm',
      sportId: item.sportId,
      sportMinutes: item.sportMinutes,
      isSport: item.isSport,
      isCustom: item.isCustom,
    );
    await _repo.updateRecord(_dayOfRecord(item), next);
    await load(silent: true);
  }

  void selectPeriod(int p) {
    selectedPeriod = p;
    safeNotify();
  }

  /// 记录时间：按餐次给一个合理默认值，之后可编辑
  String _stamp(int period) {
    final String hm = switch (period) {
      Constant.periodBreakfast => '08:00',
      Constant.periodLunch => '12:00',
      Constant.periodDinner => '18:30',
      _ => _nowHm(),
    };
    return '$dateKey $hm';
  }

  String _nowHm() {
    final DateTime n = DateTime.now();
    return '${n.hour.toString().padLeft(2, '0')}:'
        '${n.minute.toString().padLeft(2, '0')}';
  }
}
