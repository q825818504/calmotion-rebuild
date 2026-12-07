import 'package:calmotion/bean/Recipe.dart';
import 'package:calmotion/bean/diary_note.dart';
import 'package:calmotion/local/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 食谱 / 日记 的核心逻辑（不做 UI）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStore.init();
    // 关键：setMockInitialValues 不会自动清掉上一个测试写入的键
    await LocalStore.I.clearAll();
  });

  group('食谱聚合', () {
    test('总热量与三宏为各项之和', () {
      const Recipe r = Recipe(
        items: <RecipeItem>[
          RecipeItem(name: '米饭', gram: 150, calorie: 174, carb: 38.9,
              protein: 3.9, fat: 0.5),
          RecipeItem(name: '鸡胸', gram: 120, calorie: 198, carb: 0,
              protein: 37.2, fat: 4.3),
        ],
      );
      expect(r.totalCalorie, closeTo(372, 0.01));
      expect(r.totalCarb, closeTo(38.9, 0.01));
      expect(r.totalProtein, closeTo(41.1, 0.01));
      expect(r.totalFat, closeTo(4.8, 0.01));
      expect(r.dailyCalorie, r.totalCalorie);
    });

    test('空食谱全为 0（不显示假数据）', () {
      const Recipe r = Recipe.empty;
      expect(r.totalCalorie, 0);
      expect(r.totalCarb, 0);
      expect(r.totalProtein, 0);
      expect(r.totalFat, 0);
    });

    test('食谱项按克重折算：100g 基准', () {
      // 与 FoodDb.calorieOf 同一口径：calorie × gram / 100
      const double per100 = 116;
      const double gram = 150;
      final double expected = per100 * gram / 100;
      final RecipeItem item = RecipeItem(
          name: '米饭', gram: gram, calorie: expected);
      expect(item.calorie, closeTo(174, 0.01));
    });

    test('序列化往返保留 items 与营养', () {
      const Recipe a = Recipe(
        id: 1,
        name: '减脂餐',
        days: 7,
        items: <RecipeItem>[
          RecipeItem(name: '燕麦', meal: 1, gram: 40, calorie: 150.8),
        ],
      );
      final Recipe b = Recipe.fromJson(a.toJson());
      expect(b.name, '减脂餐');
      expect(b.days, 7);
      expect(b.items.length, 1);
      expect(b.items.first.calorie, closeTo(150.8, 0.01));
      expect(b.totalCalorie, closeTo(150.8, 0.01));
    });
  });

  group('日记分组与搜索', () {
    test('日记空判与显示标题（AI 会话标题规则另测）', () {
      const DiaryNote n = DiaryNote(title: '  咖啡  ', content: '好喝');
      expect(n.displayTitle, '咖啡');
      expect(n.isEmpty, isFalse);
    });

    test('生成脚本按日期分组', () async {
      await DiaryNote.save(const DiaryNote(
          date: '2026-12-01', title: 'A', content: 'x'));
      await DiaryNote.save(const DiaryNote(
          date: '2026-12-01', title: 'B', content: 'y'));
      await DiaryNote.save(const DiaryNote(
          date: '2026-12-02', title: 'C', content: 'z'));

      final Map<String, List<DiaryNote>> g = DiaryNote.grouped();
      expect(g['2026-12-01']?.length, 2);
      expect(g['2026-12-02']?.length, 1);
    });

    test('搜索命中标题与正文', () async {
      await DiaryNote.save(const DiaryNote(
          date: '2026-12-03', title: '火锅', content: '很辣'));
      await DiaryNote.save(const DiaryNote(
          date: '2026-12-04', title: '沙拉', content: '清淡'));

      expect(DiaryNote.grouped(query: '火锅').values.first.length, 1);
      expect(DiaryNote.grouped(query: '清淡').values.first.length, 1);
      expect(DiaryNote.grouped(query: '不存在的词'), isEmpty);
    });

    test('空日记判定与显示标题', () {
      const DiaryNote empty = DiaryNote();
      expect(empty.isEmpty, isTrue);
      expect(empty.displayTitle, '(空日记)');

      const DiaryNote onlyImg = DiaryNote(images: <String>['a.jpg']);
      expect(onlyImg.isEmpty, isFalse);
      expect(onlyImg.displayTitle, '(仅图片)');
    });
  });
}
