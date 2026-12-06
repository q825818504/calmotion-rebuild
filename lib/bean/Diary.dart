import '../local/json_safe.dart';

/// 饮食 / 运动记录条目 — 对应原工程 `package:fitness/bean/Diary.dart`。
///
/// 字段名取自 `libapp.so`：`foodId` `foodName` `foodPic` `foodPeriodType`
/// `calorie` `carbohydrate` `protein` `fat` `heft` `heftUnit` `eatTime`
/// `sportId` `sportName` `sportMinutes` `diaryId` `recordType`。
class DiaryItem {
  const DiaryItem({
    this.id = 0,
    this.diaryId = 0,
    this.foodId = 0,
    this.foodName = '',
    this.foodPic = '',
    this.brand = '',
    this.periodType = 0,
    this.calorie = 0,
    this.carbohydrate = 0,
    this.protein = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.calcium = 0,
    this.iron = 0,
    this.cholesterol = 0,
    this.heft = 1,
    this.heftUnit = '份',
    this.gram = 0,
    this.eatTime = '',
    this.sportId = 0,
    this.sportMinutes = 0,
    this.isSport = false,
    this.isCustom = false,
  });

  final int id;
  final int diaryId;
  final int foodId;
  final String foodName;
  final String foodPic;
  final String brand;

  /// 1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐
  final int periodType;

  final double calorie;
  final double carbohydrate;
  final double protein;
  final double fat;
  final double fiber;
  final double sodium;
  final double calcium;
  final double iron;
  final double cholesterol;

  /// 份数
  final double heft;
  final String heftUnit;

  /// 克数
  final double gram;

  /// HH:mm
  final String eatTime;

  final int sportId;
  final int sportMinutes;
  final bool isSport;
  final bool isCustom;

  String get displayName => foodName.isEmpty ? '未命名' : foodName;

  String get amountText {
    if (isSport) return '$sportMinutes 分钟';
    if (gram > 0) return '${gram.toStringAsFixed(0)}g';
    return '${heft.toStringAsFixed(heft % 1 == 0 ? 0 : 1)}$heftUnit';
  }

  /// 记录时刻（`yyyy-MM-dd HH:mm` 取后半段；仅 `HH:mm` 原样返回）
  String get timeText {
    if (eatTime.isEmpty) return '';
    final List<String> parts = eatTime.split(' ');
    return parts.length > 1 ? parts.last : eatTime;
  }

  /// 是否为非当天记录（跨天补记时用来提示日期）
  bool get isBackfill {
    final List<String> parts = eatTime.split(' ');
    if (parts.length < 2) return false;
    final DateTime? d = DateTime.tryParse(parts.first);
    if (d == null) return false;
    final DateTime now = DateTime.now();
    return d.year != now.year || d.month != now.month || d.day != now.day;
  }

  /// `MM-DD`（跨天补记时展示）
  String get dateText {
    final List<String> parts = eatTime.split(' ');
    if (parts.length < 2) return '';
    final DateTime? d = DateTime.tryParse(parts.first);
    if (d == null) return '';
    return '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  factory DiaryItem.fromJson(Map<String, dynamic> j) => DiaryItem(
        id: j.intOf('id'),
        diaryId: j.intOf('diaryId'),
        foodId: j.intOf('foodId'),
        foodName: j.strOf('foodName', j.strOf('sportName')),
        foodPic: j.strOf('foodPic', j.strOf('sportPic')),
        brand: j.strOf('brand'),
        periodType: j.intOf('foodPeriodType', j.intOf('periodType')),
        calorie: j.doubleOf('calorie'),
        carbohydrate: j.doubleOf('carbohydrate'),
        protein: j.doubleOf('protein'),
        fat: j.doubleOf('fat'),
        fiber: j.doubleOf('fiber'),
        sodium: j.doubleOf('sodium'),
        calcium: j.doubleOf('calcium'),
        iron: j.doubleOf('iron'),
        cholesterol: j.doubleOf('cholesterol'),
        heft: j.doubleOf('heft', 1),
        heftUnit: j.strOf('heftUnit', '份'),
        gram: j.doubleOf('gram', j.doubleOf('weight')),
        eatTime: j.strOf('eatTime', j.strOf('recordTime')),
        sportId: j.intOf('sportId'),
        sportMinutes: j.intOf('sportMinutes', j.intOf('sportTime')),
        // 旧数据没有 isSport 字段：运动记录一定有 sportMinutes，饮食记录没有。
        // 不能用 containsKey('sportId') 判断 —— toJson 总是写 sportId，
        // 会导致所有饮食记录读回来被误判成运动。
        isSport: j.containsKey('isSport')
            ? j.boolOf('isSport')
            : j.intOf('sportMinutes') > 0,
        isCustom: j.boolOf('isCustom'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'diaryId': diaryId,
        'foodId': foodId,
        'foodName': foodName,
        'foodPic': foodPic,
        'brand': brand,
        'foodPeriodType': periodType,
        'calorie': calorie,
        'carbohydrate': carbohydrate,
        'protein': protein,
        'fat': fat,
        'fiber': fiber,
        'sodium': sodium,
        'calcium': calcium,
        'iron': iron,
        'cholesterol': cholesterol,
        'heft': heft,
        'heftUnit': heftUnit,
        'gram': gram,
        'eatTime': eatTime,
        'sportId': sportId,
        'sportMinutes': sportMinutes,
        'isSport': isSport,
      };
}

/// 饮食日记（按天）— 对应 `package:fitness/bean/Diary.dart`
class Diary {
  const Diary({
    this.diaryId = 0,
    this.diaryDate = '',
    this.diaryText = '',
    this.diaryImage = '',
    this.calorie = 0,
    this.items = const <DiaryItem>[],
  });

  final int diaryId;
  final String diaryDate;
  final String diaryText;
  final String diaryImage;
  final double calorie;
  final List<DiaryItem> items;

  factory Diary.fromJson(Map<String, dynamic> j) => Diary(
        diaryId: j.intOf('diaryId'),
        diaryDate: j.strOf('diaryDate'),
        diaryText: j.strOf('diaryText'),
        diaryImage: j.strOf('diaryImage'),
        calorie: j.doubleOf('calorie'),
        items: j.listOf<DiaryItem>('foods', DiaryItem.fromJson),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'diaryId': diaryId,
        'diaryDate': diaryDate,
        'diaryText': diaryText,
        'diaryImage': diaryImage,
        'calorie': calorie,
        'foods': items.map((DiaryItem e) => e.toJson()).toList(),
      };
}
