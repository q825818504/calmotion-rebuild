import 'package:calmotion/bean/Profile.dart';
import 'package:calmotion/bean/food.dart';
import 'package:calmotion/local/food_db.dart';
import 'package:calmotion/small_widget/WidgetHotMap.dart';
import 'package:flutter_test/flutter_test.dart';

/// 食物份量换算、热力图分级与档案公式 —— 这三处最容易算错，
/// 且直接决定记进去的热量与展示出来的强度。
void main() {
  group('FoodDb 单位克重', () {
    test('unitGram 为 0 时按 100g 处理', () {
      const Food f = Food(foodName: '未知', calorie: 100);
      expect(FoodDb.unitGramOf(f), 100);
    });

    test('unitGram 正常时直接使用', () {
      const Food f = Food(foodName: '米饭(熟)', calorie: 116, unitGram: 150);
      expect(FoodDb.unitGramOf(f), 150);
    });

    test('一碗米饭 = 1.5 × 每100g 热量', () {
      const Food f = Food(foodName: '米饭(熟)', calorie: 116, unitGram: 150);
      expect(FoodDb.unitCalorie(f), closeTo(174, 0.01));
      expect(FoodDb.calorieOf(f, 2), closeTo(348, 0.01));
    });

    test('列表与详情两个入口口径一致', () {
      const Food f = Food(foodName: '米饭(熟)', calorie: 116, unitGram: 150);
      // 列表入口：1 份 → 按 unitGram 折算
      final double listEntry = f.calorie * FoodDb.unitGramOf(f) / 100.0;
      // 详情入口：份量 1 → gram = unitGram，factor = gram / 100
      final double detailGram = 1 * FoodDb.unitGramOf(f);
      final double detailEntry = f.calorie * (detailGram / 100.0);
      expect(listEntry, closeTo(detailEntry, 0.001));
    });
  });

  group('热力图分级', () {
    test('全 0 时全部 0 级', () {
      expect(
        WidgetHotMap.levels(<double>[0, 0, 0]),
        <int>[0, 0, 0],
      );
    });

    test('最大值为 5 级，其余按比例递增', () {
      final List<int> l =
          WidgetHotMap.levels(<double>[0, 100, 200, 500]);
      expect(l.length, 4);
      expect(l.first, 0);
      expect(l.last, 5);
      expect(l[1], greaterThanOrEqualTo(1));
      expect(l[2], greaterThan(l[1]));
    });

    test('空序列返回空', () {
      expect(WidgetHotMap.levels(<double>[]), isEmpty);
    });
  });

  group('Profile 公式', () {
    test('减脂目标的热量低于维持', () {
      final double cut = Profile.recommendCalorie(
        weightKg: 80,
        heightCm: 175,
        age: 30,
        sex: 1,
        targetWeight: 70,
      );
      final double maintain = Profile.recommendCalorie(
        weightKg: 80,
        heightCm: 175,
        age: 30,
        sex: 1,
        targetWeight: 80,
      );
      expect(cut, lessThan(maintain));
    });

    test('增重目标的热量高于维持', () {
      final double bulk = Profile.recommendCalorie(
        weightKg: 60,
        heightCm: 170,
        age: 25,
        sex: 1,
        targetWeight: 68,
      );
      final double maintain = Profile.recommendCalorie(
        weightKg: 60,
        heightCm: 170,
        age: 25,
        sex: 1,
        targetWeight: 60,
      );
      expect(bulk, greaterThan(maintain));
    });

    test('结果被钳制在 1000~4000', () {
      final double low = Profile.recommendCalorie(
        weightKg: 35,
        heightCm: 140,
        age: 80,
        sex: 2,
        targetWeight: 35,
      );
      expect(low, greaterThanOrEqualTo(1000));
      expect(low, lessThanOrEqualTo(4000));
    });

    test('BMI 与分级', () {
      const Profile p = Profile(height: 170, weight: 65);
      expect(p.bmi, closeTo(22.49, 0.01));
      expect(p.bmiLevel, '正常');

      expect(const Profile(height: 170, weight: 50).bmiLevel, '体重过低');
      expect(const Profile(height: 170, weight: 72).bmiLevel, '超重');
      expect(const Profile(height: 170, weight: 85).bmiLevel, '肥胖');
    });

    test('理想体重按 BMI 22 计算', () {
      const Profile p = Profile(height: 170);
      expect(p.idealWeight, closeTo(22 * 1.7 * 1.7, 0.01));
    });

    test('Profile 值相等可用于判断档案变化', () {
      const Profile a = Profile(name: '我', weight: 65);
      const Profile b = Profile(name: '我', weight: 65);
      const Profile c = Profile(name: '我', weight: 70);
      expect(a, b);
      expect(a == c, isFalse);
    });
  });
}
