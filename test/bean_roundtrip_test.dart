import 'dart:convert';

import 'package:calmotion/bean/Diary.dart';
import 'package:calmotion/bean/Fasting.dart';
import 'package:calmotion/bean/Profile.dart';
import 'package:calmotion/bean/Recipe.dart';
import 'package:calmotion/bean/body_data.dart';
import 'package:calmotion/bean/body_plan.dart';
import 'package:calmotion/bean/fasting_record.dart';
import 'package:calmotion/bean/food.dart';
import 'package:calmotion/bean/food_heft.dart';
import 'package:calmotion/bean/sport.dart';
import 'package:calmotion/pages/aiAgent/models/ai_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// 全模型序列化往返测试。
///
/// 目的：`fromJson(toJson(x)).toJson()` 必须与 `x.toJson()` 完全一致。
/// 这条不变式能一次性抓住两类问题：
/// 1. `toJson` 漏写字段（本地存档会丢数据）
/// 2. `fromJson` 用了错误的兜底判断 —— 例如曾经用
///    `containsKey('sportId')` 推断 `isSport`，导致所有饮食记录读回来变成运动。
void main() {
  /// 断言往返幂等
  void roundTrip<T>(
    String name,
    T model,
    Map<String, dynamic> Function(T) toJson,
    T? Function(Map<String, dynamic>) fromJson,
  ) {
    test(name, () {
      final Map<String, dynamic> first = toJson(model);
      final T? parsed = fromJson(first);
      expect(parsed, isNotNull, reason: '$name 反序列化返回 null');
      final Map<String, dynamic> second = toJson(parsed as T);
      expect(
        jsonEncode(second),
        jsonEncode(first),
        reason: '$name 往返后 JSON 不一致 —— 有字段在 toJson 漏写或 fromJson 误读',
      );
    });
  }

  group('饮食记录', () {
    const DiaryItem food = DiaryItem(
      id: 11,
      diaryId: 22,
      foodId: 33,
      foodName: '米饭(熟)',
      foodPic: 'p.png',
      brand: '自炊',
      periodType: 2,
      calorie: 174,
      carbohydrate: 38.9,
      protein: 3.9,
      fat: 0.5,
      fiber: 0.5,
      sodium: 3,
      calcium: 7,
      iron: 0.2,
      cholesterol: 0,
      heft: 1,
      heftUnit: '碗',
      gram: 150,
      eatTime: '2026-06-01 12:00',
      isCustom: true,
    );

    const DiaryItem sport = DiaryItem(
      id: 44,
      foodName: '慢跑',
      sportId: 7,
      sportMinutes: 30,
      calorie: 220,
      isSport: true,
      eatTime: '2026-06-01 19:00',
    );

    roundTrip<DiaryItem>('饮食项往返（isSport 必须保持 false）', food,
        (DiaryItem e) => e.toJson(), DiaryItem.fromJson);

    roundTrip<DiaryItem>('运动项往返（isSport 必须保持 true）', sport,
        (DiaryItem e) => e.toJson(), DiaryItem.fromJson);

    test('饮食项读回后 foodOf 能取到（回归：曾被误判为运动）', () {
      final DiaryItem back = DiaryItem.fromJson(food.toJson());
      expect(back.isSport, isFalse);
      expect(back.foodName, '米饭(熟)');
    });

    test('运动项读回后仍是运动', () {
      final DiaryItem back = DiaryItem.fromJson(sport.toJson());
      expect(back.isSport, isTrue);
      expect(back.sportMinutes, 30);
    });

    test('缺少 isSport 的旧数据按 sportMinutes 推断', () {
      final Map<String, dynamic> legacy = <String, dynamic>{
        'foodName': '旧饮食',
        'calorie': 100,
        'sportId': 0,
        'sportMinutes': 0,
      };
      expect(DiaryItem.fromJson(legacy).isSport, isFalse);

      final Map<String, dynamic> legacySport = <String, dynamic>{
        'foodName': '旧运动',
        'calorie': 100,
        'sportId': 3,
        'sportMinutes': 40,
      };
      expect(DiaryItem.fromJson(legacySport).isSport, isTrue);
    });

    roundTrip<Diary>(
        '日记往返',
        const Diary(
          diaryId: 1,
          diaryDate: '2026-06-01',
          diaryText: '备注',
          diaryImage: 'i.png',
          calorie: 500,
        ),
        (Diary d) => d.toJson(),
        Diary.fromJson);
  });

  group('食物 / 份量 / 运动', () {
    roundTrip<Food>(
        '食物往返',
        const Food(
          foodId: 1,
          foodName: '米饭(熟)',
          foodPic: 'f.png',
          brand: '自炊',
          foodType: 0,
          calorie: 116,
          carbohydrate: 25.9,
          protein: 2.6,
          fat: 0.3,
          fiber: 0.3,
          sodium: 2,
          calcium: 7,
          iron: 0.2,
          cholesterol: 0,
          foodScore: 80,
          isCustom: true,
          isCollect: true,
          unit: '碗',
          unitGram: 150,
        ),
        (Food f) => f.toJson(),
        Food.fromJson);

    roundTrip<FoodHeft>(
        '份量往返',
        const FoodHeft(
          foodHeftId: 2,
          foodId: 1,
          heft: 1.5,
          heftUnit: '碗',
          gram: 225,
          calorie: 261,
          isDefault: true,
        ),
        (FoodHeft f) => f.toJson(),
        FoodHeft.fromJson);

    roundTrip<Sport>(
        '运动往返',
        const Sport(
          sportId: 3,
          sportName: '慢跑',
          sportPic: 's.png',
          calorie: 7,
          sportUnit: '分钟',
          isCustom: true,
          sportLabels: '有氧',
        ),
        (Sport s) => s.toJson(),
        Sport.fromJson);
  });

  group('断食', () {
    roundTrip<Fasting>(
        '断食状态往返',
        const Fasting(
          fastingId: 1,
          fastingPlan: '16:8',
          fastingPlanWithPeriod: '16:8',
          fastingStartTime: '2026-06-01 22:00',
          fastingEndTime: '2026-06-02 14:00',
          fastingStatus: 2,
          fastingHourTotal: 16,
          planHours: 16,
          planEatHours: 8,
        ),
        (Fasting f) => f.toJson(),
        Fasting.fromJson);

    roundTrip<FastingRecord>(
        '断食记录往返',
        const FastingRecord(
          recordId: 1,
          recordDate: '2026-06-02',
          fastingHourTotal: 14,
          fastingDayTotal: 3,
          fastingPerDayHour: 16,
          fastingPerDayMinute: 30,
          fastingStatus: 2,
        ),
        (FastingRecord f) => f.toJson(),
        FastingRecord.fromJson);
  });

  group('身体数据', () {
    roundTrip<BodyData>(
        '体成分往返',
        const BodyData(
          bodyId: 1,
          recordDate: '2026-06-01',
          weight: 68.4,
          height: 172,
          bmi: 23.1,
          fatRate: 18.2,
          fatMass: 12.4,
          fatFreeMass: 56,
          muscleMass: 30,
          boneMass: 3.1,
          waterMass: 38,
          proteinMass: 11,
          visceralFat: 7,
          basalMetabolism: 1580,
          bodyAge: 28,
          fattyLiverRisk: 1,
          muscleRate: 43.9,
        ),
        (BodyData b) => b.toJson(),
        BodyData.fromJson);

    roundTrip<BodyPlan>(
        '目标计划往返',
        const BodyPlan(
          planId: 1,
          aimType: 1,
          aimValue: 62,
          currentWeight: 68,
          targetWeight: 62,
          startWeight: 70,
          startDate: '2026-05-01',
          endDate: '2026-08-01',
          speed: 0.5,
          isFinished: false,
        ),
        (BodyPlan b) => b.toJson(),
        BodyPlan.fromJson);
  });

  group('档案与食谱', () {
    roundTrip<Profile>(
        '档案往返',
        const Profile(
          name: '测试',
          avatar: 'a.png',
          sex: 2,
          birth: '1998-03-01',
          height: 165,
          weight: 55.5,
          targetWeight: 52,
          caloriePlan: 1500,
          carbPercent: 0.5,
          proteinPercent: 0.2,
          fatPercent: 0.3,
          waterPlan: 1800,
          unitType: 1,
          region: 'JP',
          language: 'ja',
          guideDone: true,
          createdAt: 1700000000000,
        ),
        (Profile p) => p.toJson(),
        Profile.fromJson);

    roundTrip<Recipe>(
        '食谱往返',
        const Recipe(
          id: 9,
          name: '减脂三餐',
          desc: '描述',
          coverAsset: 'c.png',
          days: 7,
          createdAt: 1700000000000,
          items: <RecipeItem>[
            RecipeItem(
              foodId: 1,
              name: '燕麦片(干)',
              meal: 1,
              gram: 40,
              calorie: 150.8,
              carb: 26.5,
              protein: 6,
              fat: 2.7,
            ),
          ],
        ),
        (Recipe r) => r.toJson(),
        Recipe.fromJson);

    roundTrip<RecipeItem>(
        '食谱项往返',
        const RecipeItem(
          foodId: 2,
          name: '牛奶(全脂)',
          meal: 1,
          gram: 250,
          calorie: 162.5,
          carb: 12.3,
          protein: 8,
          fat: 9,
        ),
        (RecipeItem r) => r.toJson(),
        RecipeItem.fromJson);
  });

  group('AI 分区', () {
    test('文本分区往返', () {
      const AiTextPart p = AiTextPart('你好\n世界');
      final AiPart? back = aiPartFromJson(p.toJson());
      expect(back, isA<AiTextPart>());
      expect((back as AiTextPart).text, '你好\n世界');
    });

    test('思考分区往返', () {
      const AiThoughtPart p = AiThoughtPart(
        steps: <String>['读取记录', '比对预算'],
        elapsedMs: 900,
      );
      final AiPart? back = aiPartFromJson(p.toJson());
      expect(back, isA<AiThoughtPart>());
      final AiThoughtPart t = back as AiThoughtPart;
      expect(t.steps.length, 2);
      expect(t.steps.first, '读取记录');
      expect(t.elapsedMs, 900);
    });

    test('卡片分区往返（含 kind 与强调行）', () {
      const AiCardPart p = AiCardPart(
        AiCardData(
          kind: AiCardKind.targets,
          title: '今日热量',
          rows: <AiCardRow>[
            AiCardRow(label: '预算', value: '1650', unit: 'kcal'),
            AiCardRow(
              label: '已摄入',
              value: '860',
              unit: 'kcal',
              emphasized: true,
            ),
          ],
          footer: '仅供参考',
        ),
      );
      final AiPart? back = aiPartFromJson(p.toJson());
      expect(back, isA<AiCardPart>());
      final AiCardData d = (back as AiCardPart).data;
      expect(d.kind, AiCardKind.targets);
      expect(d.title, '今日热量');
      expect(d.rows.length, 2);
      expect(d.rows[1].emphasized, isTrue);
      expect(d.footer, '仅供参考');
    });

    test('外链与动作分区往返', () {
      const AiUrlPart u = AiUrlPart(
        title: '文档',
        url: 'https://example.com',
        desc: '说明',
      );
      final AiPart? ub = aiPartFromJson(u.toJson());
      expect((ub as AiUrlPart).url, 'https://example.com');

      const AiActionPart a = AiActionPart(label: '去记录', action: 'add_food');
      final AiPart? ab = aiPartFromJson(a.toJson());
      expect((ab as AiActionPart).action, 'add_food');
    });

    test('消息往返保留顺序与角色', () {
      final AiMessage m = AiMessage(
        id: 7,
        fromUser: false,
        parts: const <AiPart>[
          AiTextPart('分析结果'),
          AiCardPart(AiCardData(
            kind: AiCardKind.food,
            title: '进度',
            rows: <AiCardRow>[AiCardRow(label: '蛋白', value: '52')],
          )),
        ],
      );
      final AiMessage? back = aiMessageFromJson(m.toJson());
      expect(back, isNotNull);
      expect(back!.id, 7);
      expect(back.fromUser, isFalse);
      expect(back.parts.length, 2);
      expect(back.parts.first, isA<AiTextPart>());
      expect(back.parts.last, isA<AiCardPart>());
    });

    test('空分区消息返回 null', () {
      expect(
        aiMessageFromJson(<String, dynamic>{'id': 1, 'parts': <dynamic>[]}),
        isNull,
      );
    });
  });
}
