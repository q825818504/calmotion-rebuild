import '../local/json_safe.dart';

/// 本地档案 —— 替代原工程的 `bean/User.dart`（账号模型）。
///
/// 本地无限制版刻意**去掉**了：
/// `userId` / `token` / `phone` / `email` / `userVipType` / `vipEndTime`
/// / `aiLeftTimes` / `aiBattery` / `integral` / `signDays`。
/// 保留的全是"不依赖服务端也能成立"的身体与目标参数。
class Profile {
  const Profile({
    this.name = '我',
    this.avatar = '',
    this.sex = 1,
    this.birth = '',
    this.height = 170,
    this.weight = 65,
    this.targetWeight = 60,
    this.caloriePlan = 1650,
    this.carbPercent = 0.56,
    this.proteinPercent = 0.16,
    this.fatPercent = 0.28,
    this.waterPlan = 2000,
    this.unitType = 0,
    this.region = 'CN',
    this.language = 'zh',
    this.guideDone = false,
    this.createdAt = 0,
  });

  final String name;
  final String avatar;

  /// 1 男 / 2 女
  final int sex;

  /// yyyy-MM-dd，可留空
  final String birth;

  final double height;
  final double weight;
  final double targetWeight;

  /// 每日推荐摄入（本地按公式算，也允许手动改）
  final double caloriePlan;

  final double carbPercent;
  final double proteinPercent;
  final double fatPercent;

  /// 每日饮水目标 ml
  final double waterPlan;

  /// 0 公制 / 1 英制
  final int unitType;

  final String region;
  final String language;
  final bool guideDone;

  /// 创建时间戳（毫秒），首启时写入
  final int createdAt;

  static const Profile empty = Profile();

  /// 由身高体重与目标推算推荐热量（Mifflin-St Jeor + 减脂缺口）
  ///
  /// 本地版不依赖服务端，因此把原应用 `getRecommendedCaloriePlan` 的
  /// 主干算法放在客户端：
  ///   BMR = 10*kg + 6.25*cm - 5*age + (男 +5 / 女 -161)
  ///   TDEE = BMR * 1.375（轻度活动）
  ///   减脂：TDEE * 0.85；增重：TDEE * 1.1；保持：TDEE
  static double recommendCalorie({
    required double weightKg,
    required double heightCm,
    required int age,
    required int sex,
    required double targetWeight,
  }) {
    final double bmr = 10 * weightKg +
        6.25 * heightCm -
        5 * age +
        (sex == 2 ? -161 : 5);
    final double tdee = bmr * 1.375;
    final double delta = targetWeight - weightKg;
    double plan;
    if (delta <= -0.5) {
      plan = tdee * 0.85;
    } else if (delta >= 0.5) {
      plan = tdee * 1.10;
    } else {
      plan = tdee;
    }
    // 安全下限：不低于 BMR，避免出现极端值
    if (plan < bmr) plan = bmr;
    return plan.clamp(1000, 4000);
  }

  /// BMI
  double get bmi {
    if (height <= 0) return 0;
    final double m = height / 100.0;
    return weight / (m * m);
  }

  /// BMI 分级（依据《中国肥胖预防和控制蓝皮书》）
  String get bmiLevel {
    final double v = bmi;
    if (v <= 0) return '—';
    if (v < 18.5) return '体重过低';
    if (v < 24) return '正常';
    if (v < 28) return '超重';
    return '肥胖';
  }

  /// 理想体重（BMI 22）
  double get idealWeight {
    if (height <= 0) return 0;
    final double m = height / 100.0;
    return 22 * m * m;
  }

  Profile copyWith({
    String? name,
    String? avatar,
    int? sex,
    String? birth,
    double? height,
    double? weight,
    double? targetWeight,
    double? caloriePlan,
    double? carbPercent,
    double? proteinPercent,
    double? fatPercent,
    double? waterPlan,
    int? unitType,
    String? region,
    String? language,
    bool? guideDone,
    int? createdAt,
  }) =>
      Profile(
        name: name ?? this.name,
        avatar: avatar ?? this.avatar,
        sex: sex ?? this.sex,
        birth: birth ?? this.birth,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        targetWeight: targetWeight ?? this.targetWeight,
        caloriePlan: caloriePlan ?? this.caloriePlan,
        carbPercent: carbPercent ?? this.carbPercent,
        proteinPercent: proteinPercent ?? this.proteinPercent,
        fatPercent: fatPercent ?? this.fatPercent,
        waterPlan: waterPlan ?? this.waterPlan,
        unitType: unitType ?? this.unitType,
        region: region ?? this.region,
        language: language ?? this.language,
        guideDone: guideDone ?? this.guideDone,
        createdAt: createdAt ?? this.createdAt,
      );

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: j.strOf('name', '我'),
        avatar: j.strOf('avatar'),
        sex: j.intOf('sex', 1),
        birth: j.strOf('birth'),
        height: j.doubleOf('height', 170),
        weight: j.doubleOf('weight', 65),
        targetWeight: j.doubleOf('targetWeight', 60),
        caloriePlan: j.doubleOf('caloriePlan', 1650),
        carbPercent: j.doubleOf('carbPercent', 0.56),
        proteinPercent: j.doubleOf('proteinPercent', 0.16),
        fatPercent: j.doubleOf('fatPercent', 0.28),
        waterPlan: j.doubleOf('waterPlan', 2000),
        unitType: j.intOf('unitType'),
        region: j.strOf('region', 'CN'),
        language: j.strOf('language', 'zh'),
        guideDone: j.boolOf('guideDone'),
        createdAt: j.intOf('createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'avatar': avatar,
        'sex': sex,
        'birth': birth,
        'height': height,
        'weight': weight,
        'targetWeight': targetWeight,
        'caloriePlan': caloriePlan,
        'carbPercent': carbPercent,
        'proteinPercent': proteinPercent,
        'fatPercent': fatPercent,
        'waterPlan': waterPlan,
        'unitType': unitType,
        'region': region,
        'language': language,
        'guideDone': guideDone,
        'createdAt': createdAt,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Profile &&
        other.name == name &&
        other.avatar == avatar &&
        other.sex == sex &&
        other.birth == birth &&
        other.height == height &&
        other.weight == weight &&
        other.targetWeight == targetWeight &&
        other.caloriePlan == caloriePlan &&
        other.carbPercent == carbPercent &&
        other.proteinPercent == proteinPercent &&
        other.fatPercent == fatPercent &&
        other.waterPlan == waterPlan &&
        other.unitType == unitType &&
        other.region == region &&
        other.language == language &&
        other.guideDone == guideDone &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        name,
        avatar,
        sex,
        birth,
        height,
        weight,
        targetWeight,
        caloriePlan,
        carbPercent,
        proteinPercent,
        fatPercent,
        waterPlan,
        unitType,
        region,
        language,
        guideDone,
        createdAt,
      );
}
