import 'package:calmotion/bean/Diary.dart';
import 'package:calmotion/local/backup_service.dart';
import 'package:calmotion/local/local_repository.dart';
import 'package:calmotion/local/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 备份往返：导出 → 清空 → 覆盖恢复 / 合并恢复
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final LocalRepository repo = LocalRepository.I;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStore.init();
    await repo.wipeAll();
  });

  Future<void> seed() async {
    await repo.saveProfile(repo.loadProfile().copyWith(
          name: '测试',
          height: 172,
          weight: 68,
          targetWeight: 62,
          caloriePlan: 1700,
        ));
    await repo.addRecord(DiaryItem(
      foodName: '米饭(熟)',
      periodType: 2,
      calorie: 174,
      carbohydrate: 38.9,
      protein: 3.9,
      fat: 0.5,
      gram: 150,
      eatTime: '2026-06-01 12:00',
    ));
    await repo.addWater(DateTime(2026, 6, 1), 800);
    await repo.addFastingSession(
      DateTime(2026, 6, 1, 22, 0),
      DateTime(2026, 6, 2, 14, 0),
    );
  }

  group('导出格式', () {
    test('payload 含 app / version / data', () async {
      await seed();
      final Map<String, dynamic> payload = BackupService.buildPayload();
      expect(payload['app'], 'calmotion');
      expect(payload['version'], 1);
      expect(payload['data'], isA<Map<String, dynamic>>());
      expect((payload['data'] as Map<String, dynamic>).isNotEmpty, isTrue);
    });

    test('导出的 JSON 能被解析回来', () async {
      await seed();
      final String json = BackupService.buildJson();
      final BackupParseResult r = BackupService.parse(json);
      expect(r.ok, isTrue);
      expect(r.count, greaterThan(0));
    });
  });

  group('解析校验', () {
    test('空文本被拒绝', () {
      expect(BackupService.parse('').ok, isFalse);
    });

    test('非 JSON 被拒绝', () {
      expect(BackupService.parse('hello').ok, isFalse);
    });

    test('别的应用的备份被拒绝', () {
      expect(
        BackupService.parse('{"app":"other","version":1,"data":{}}').ok,
        isFalse,
      );
    });

    test('版本过新被拒绝', () {
      expect(
        BackupService.parse('{"app":"calmotion","version":99,"data":{}}').ok,
        isFalse,
      );
    });
  });

  group('覆盖式恢复', () {
    test('清空后恢复，数据与导出时一致', () async {
      await seed();
      final String json = BackupService.buildJson();
      final int before =
          repo.recordsOf(DateTime(2026, 6, 1)).length;

      await repo.wipeAll();
      expect(repo.recordsOf(DateTime(2026, 6, 1)).isEmpty, isTrue);

      final int n = await BackupService.restoreFromText(json);
      expect(n, greaterThan(0));

      expect(repo.recordsOf(DateTime(2026, 6, 1)).length, before);
      expect(repo.waterOf(DateTime(2026, 6, 1)), 800);
      expect(repo.loadProfile().name, '测试');
      expect(repo.fastingHoursOf(DateTime(2026, 6, 2)), closeTo(14, 0.02));
    });
  });

  group('合并式恢复', () {
    test('不冲掉本机已有记录，且档案保留本机', () async {
      await seed();
      final String backupJson = BackupService.buildJson();

      // 模拟"新手机"：清空后只有一条不同日期的记录 + 自己的档案
      await repo.wipeAll();
      await repo.saveProfile(repo.loadProfile().copyWith(
            name: '新机',
            height: 180,
            caloriePlan: 1900,
          ));
      await repo.addRecord(DiaryItem(
        foodName: '鸡蛋',
        periodType: 1,
        calorie: 72,
        eatTime: '2026-06-05 08:00',
      ));

      await BackupService.restoreFromText(backupJson, merge: true);

      // 旧机的 6-01 合并进来，新机的 6-05 还在
      expect(repo.recordsOf(DateTime(2026, 6, 1)).length, 1);
      expect(repo.recordsOf(DateTime(2026, 6, 5)).length, 1);
      // 档案保留本机（新机）的
      expect(repo.loadProfile().name, '新机');
      expect(repo.loadProfile().height, 180);
    });

    test('同一天饮水取较大值', () async {
      await repo.addWater(DateTime(2026, 6, 1), 300);
      final String backupJson = BackupService.buildJson();

      await LocalStore.I.setByKey('water.2026-06-01', '{"ml":1200}');

      await BackupService.restoreFromText(backupJson, merge: true);
      // 备份里只有 300，本机 1200 更大，应保留 1200
      expect(repo.waterOf(DateTime(2026, 6, 1)), 1200);
    });
  });
}
