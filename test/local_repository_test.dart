import 'package:calmotion/bean/Diary.dart';
import 'package:calmotion/local/local_repository.dart';
import 'package:calmotion/local/local_store.dart';
import 'package:calmotion/view_model/hot_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地仓库的核心不变量：
/// - 日期键格式
/// - 删空当天记录后不残留键（否则「累计记录天数」虚高）
/// - 断食跨天按自然日拆分
/// - 连续记录天数
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final LocalRepository repo = LocalRepository.I;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStore.init();
    await repo.wipeAll();
  });

  group('日期键', () {
    test('dateKey 补零到 yyyy-MM-dd', () {
      expect(LocalRepository.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(LocalRepository.dateKey(DateTime(2026, 12, 31)), '2026-12-31');
    });
  });

  group('记录增删', () {
    test('新增后当天可查到，recordedDates 含该日', () async {
      final DateTime day = DateTime(2026, 3, 10);
      await repo.addRecord(DiaryItem(
        foodName: '米饭(熟)',
        periodType: 2,
        calorie: 174,
        carbohydrate: 38.9,
        protein: 3.9,
        fat: 0.5,
        gram: 150,
        eatTime: '2026-03-10 12:00',
      ));

      final List<DiaryItem> list = repo.recordsOf(day);
      expect(list.length, 1);
      expect(list.first.foodName, '米饭(熟)');
      expect(list.first.calorie, 174);
      expect(repo.recordedDates(), contains('2026-03-10'));
    });

    test('删光当天记录后键被移除，天数为 0', () async {
      await repo.addRecord(DiaryItem(
        foodName: '鸡蛋',
        periodType: 1,
        calorie: 72,
        eatTime: '2026-03-11 08:00',
      ));
      final List<DiaryItem> before = repo.recordsOf(DateTime(2026, 3, 11));
      expect(before.length, 1);

      await repo.removeRecord(DateTime(2026, 3, 11), before.first.id);

      expect(repo.recordsOf(DateTime(2026, 3, 11)).isEmpty, isTrue);
      expect(repo.recordedDates(), isNot(contains('2026-03-11')));
    });

    test('修改份量按比例缩放热量与三宏', () async {
      await repo.addRecord(DiaryItem(
        foodId: 1,
        foodName: '鸡胸肉',
        periodType: 2,
        calorie: 165,
        carbohydrate: 0,
        protein: 31,
        fat: 3.6,
        heft: 1,
        gram: 100,
        eatTime: '2026-03-12 12:30',
      ));
      final DiaryItem item = repo.recordsOf(DateTime(2026, 3, 12)).first;

      final double factor = 0.5 / item.heft;
      await repo.updateRecord(
        DateTime(2026, 3, 12),
        DiaryItem(
          id: item.id,
          foodName: item.foodName,
          periodType: item.periodType,
          calorie: item.calorie * factor,
          protein: item.protein * factor,
          fat: item.fat * factor,
          heft: 0.5,
          gram: item.gram * factor,
          eatTime: item.eatTime,
        ),
      );

      final DiaryItem after = repo.recordsOf(DateTime(2026, 3, 12)).first;
      expect(after.heft, 0.5);
      expect(after.calorie, closeTo(82.5, 0.01));
      expect(after.protein, closeTo(15.5, 0.01));
    });
  });

  group('饮水', () {
    test('累加并读取', () async {
      final DateTime day = DateTime(2026, 4, 1);
      expect(repo.waterOf(day), 0);
      await repo.addWater(day, 250);
      await repo.addWater(day, 500);
      expect(repo.waterOf(day), 750);
    });

    test('weekWater 返回 7 个值', () {
      expect(repo.weekWater().length, 7);
    });
  });

  group('断食', () {
    test('跨天断食按自然日拆分', () async {
      final DateTime start = DateTime(2026, 5, 1, 22, 0);
      final DateTime end = DateTime(2026, 5, 2, 14, 0); // 16 小时
      await repo.addFastingSession(start, end);

      expect(repo.fastingHoursOf(DateTime(2026, 5, 1)), closeTo(2.0, 0.02));
      expect(repo.fastingHoursOf(DateTime(2026, 5, 2)), closeTo(14.0, 0.02));
    });

    test('同日断食不拆分，多次累加', () async {
      await repo.addFastingSession(
        DateTime(2026, 5, 3, 8, 0),
        DateTime(2026, 5, 3, 16, 0), // 8h
      );
      await repo.addFastingSession(
        DateTime(2026, 5, 3, 20, 0),
        DateTime(2026, 5, 3, 22, 0), // 2h
      );
      expect(repo.fastingHoursOf(DateTime(2026, 5, 3)), closeTo(10.0, 0.02));
    });


    test('记录每日计划，切换计划不影响历史判定', () async {
      await repo.addFastingSession(
        DateTime(2026, 7, 1, 8, 0),
        DateTime(2026, 7, 1, 22, 0), // 14h
        planHours: 14,
      );
      expect(repo.fastingHoursOf(DateTime(2026, 7, 1)), closeTo(14, 0.02));
      expect(repo.fastingPlanOf(DateTime(2026, 7, 1)), 14);

      // 换到 16:8 后再看历史，仍应记得当时用的是 14
      await repo.saveFasting(state: 1, planHours: 16);
      expect(repo.fastingPlanOf(DateTime(2026, 7, 1)), 14);
      expect(repo.fastingWeekPlans().length, 7);
    });

    test('结束早于开始时不写入', () async {
      await repo.addFastingSession(
        DateTime(2026, 5, 4, 12, 0),
        DateTime(2026, 5, 4, 10, 0),
      );
      expect(repo.fastingHoursOf(DateTime(2026, 5, 4)), 0);
    });

    test('状态读写与清空', () async {
      await repo.saveFasting(
        state: 1,
        startAt: DateTime(2026, 5, 5, 9, 0),
        planHours: 16,
      );
      final Map<String, dynamic> st = repo.fastingState();
      expect(st['state'], 1);
      expect(st['planHours'], 16);

      await repo.clearFastingWeek();
      expect(repo.fastingState()['state'], 0);
    });
  });

  group('连续记录天数', () {
    test('无记录时为 0', () {
      expect(repo.streakDays(), 0);
    });

    test('连续两天（含今天）计为 2', () async {
      final DateTime now = DateTime.now();
      final DateTime yesterday = now.subtract(const Duration(days: 1));
      String stamp(DateTime d) => '${LocalRepository.dateKey(d)} 12:00';

      await repo.addRecord(DiaryItem(
        foodName: 'A',
        calorie: 100,
        eatTime: stamp(now),
      ));
      await repo.addRecord(DiaryItem(
        foodName: 'B',
        calorie: 100,
        eatTime: stamp(yesterday),
      ));

      expect(repo.streakDays(), 2);
    });
  });

  group('HotModel 编辑记录', () {
    test('修改时刻只改时间，不改日期与热量', () async {
      final HotModel m = HotModel();
      await m.addFoodRecord(
        foodId: 1,
        foodName: '测试食物',
        period: 2,
        calorie: 200,
      );
      final DiaryItem item = m.data.foodList.first;
      final String datePart = item.eatTime.split(' ').first;
      expect(item.calorie, 200);

      await m.updateRecordTime(item, '21:15');

      final DiaryItem after = m.data.foodList.first;
      expect(after.timeText, '21:15');
      expect(after.eatTime.split(' ').first, datePart);
      expect(after.calorie, 200);
      m.dispose();
    });

    test('修改份量按比例缩放且日期不变', () async {
      final HotModel m = HotModel();
      await m.addFoodRecord(
        foodId: 2,
        foodName: '鸡胸肉',
        period: 2,
        calorie: 165,
        protein: 31,
      );
      final DiaryItem item = m.data.foodList.first;
      await m.updateRecordHeft(item, 2);

      final DiaryItem after = m.data.foodList.first;
      expect(after.heft, 2);
      expect(after.calorie, closeTo(330, 0.01));
      expect(after.protein, closeTo(62, 0.01));
      expect(after.eatTime.split(' ').first, item.eatTime.split(' ').first);
      m.dispose();
    });

    test('微量元素随记录落库并聚合到 HomeData', () async {
      final HotModel m = HotModel();
      await m.addFoodRecord(
        foodId: 1,
        foodName: '牛奶(全脂)',
        period: 1,
        calorie: 162,
        protein: 8,
        fat: 9,
        fiber: 0,
        sodium: 110,
        calcium: 260,
        iron: 0.2,
        cholesterol: 30,
      );

      expect(m.data.calcium, closeTo(260, 0.01));
      expect(m.data.iron, closeTo(0.2, 0.01));
      expect(m.data.cholesterol, closeTo(30, 0.01));
      expect(m.data.sodium, closeTo(110, 0.01));
      m.dispose();
    });

    test('修改份量时微量元素同步缩放', () async {
      final HotModel m = HotModel();
      await m.addFoodRecord(
        foodId: 2,
        foodName: '豆腐(北)',
        period: 2,
        calorie: 116,
        calcium: 138,
        iron: 2.4,
        cholesterol: 0,
      );
      final DiaryItem item = m.data.foodList.first;
      await m.updateRecordHeft(item, 2);

      expect(m.data.foodList.first.calcium, closeTo(276, 0.01));
      expect(m.data.foodList.first.iron, closeTo(4.8, 0.01));
      m.dispose();
    });

    test('删除记录后当日聚合归零', () async {
      final HotModel m = HotModel();
      await m.addFoodRecord(
        foodId: 3,
        foodName: '米饭',
        period: 1,
        calorie: 174,
      );
      expect(m.data.calorieIn, 174);
      await m.deleteRecord(m.data.foodList.first.id);
      expect(m.data.foodList, isEmpty);
      expect(m.data.calorieIn, 0);
      m.dispose();
    });
  });


  group('食物收藏', () {
    test('切换收藏并持久化', () async {
      expect(repo.isFoodCollected(1), isFalse);
      expect(await repo.toggleFoodCollect(1), isTrue);
      expect(repo.isFoodCollected(1), isTrue);
      expect(repo.collectedFoodIds(), contains(1));

      expect(await repo.toggleFoodCollect(1), isFalse);
      expect(repo.isFoodCollected(1), isFalse);
      expect(repo.collectedFoodIds(), isEmpty);
    });

    test('最新收藏排在最前', () async {
      await repo.toggleFoodCollect(1);
      await repo.toggleFoodCollect(2);
      await repo.toggleFoodCollect(3);
      expect(repo.collectedFoodIds().take(3).toList(), <int>[3, 2, 1]);
    });

    test('非法 id 不写入', () async {
      expect(await repo.toggleFoodCollect(0), isFalse);
      expect(repo.collectedFoodIds(), isEmpty);
    });
  });

  group('报告聚合', () {
    test('weekCalories 长度 7 且能统计到当天', () async {
      final DateTime now = DateTime.now();
      await repo.addRecord(DiaryItem(
        foodName: 'C',
        calorie: 500,
        eatTime: '${LocalRepository.dateKey(now)} 19:00',
      ));
      final List<double> week = repo.weekCalories();
      expect(week.length, 7);
      expect(week.reduce((double a, double b) => a + b), closeTo(500, 0.01));
    });

    test('achievedDays 排除 0 与超标', () {
      expect(repo.achievedDays(<double>[0, 1000, 1600, 2000], 1650), 2);
    });
  });
}
