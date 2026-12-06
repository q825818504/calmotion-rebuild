import '../network/result.dart';

/// 用户模型 — 对应原工程 `lib/bean/User.dart`。
///
/// 字段名取自 `libapp.so` 中出现的 JSON key：
/// `userId` `userName` `userHead` `phone` `userSex` `userBirth` `height` `weight`
/// `userVipType` `userEmail` `avatarUrl` `userFitnessLevel` `userSportsLevel`
/// `targetWeight` `userPrivacy` `token`。
class User {
  const User({
    this.userId = 0,
    this.userName = '',
    this.userHead = '',
    this.avatarUrl = '',
    this.phone = '',
    this.email = '',
    this.token = '',
    this.sex = 0,
    this.birth = '',
    this.height = 0,
    this.weight = 0,
    this.targetWeight = 0,
    this.vipType = 0,
    this.vipEndTime = '',
    this.fitnessLevel = 0,
    this.sportsLevel = 0,
    this.bmi = 0,
    this.bodyFatRate = 0,
    this.idealWeight = 0,
    this.caloriePlan = 0,
    this.carbPercent = 0.56,
    this.proteinPercent = 0.16,
    this.fatPercent = 0.28,
    this.region = 'CN',
    this.language = 'zh',
    this.unitType = 0,
    this.aiLeftTimes = 0,
    this.aiBattery = 0,
    this.integral = 0,
    this.signDays = 0,
    this.guideDone = false,
    this.privacyAgreed = false,
  });

  final int userId;
  final String userName;
  final String userHead;
  final String avatarUrl;
  final String phone;
  final String email;
  final String token;

  /// 0 未知 / 1 男 / 2 女
  final int sex;

  /// yyyy-MM-dd
  final String birth;

  /// cm
  final double height;

  /// kg
  final double weight;
  final double targetWeight;

  /// 0 普通 / 1 Premium / 2 Premium Plus
  final int vipType;
  final String vipEndTime;

  /// 0 新手 / 1 初级 / 2 中级 / 3 高级
  final int fitnessLevel;
  final int sportsLevel;

  final double bmi;
  final double bodyFatRate;
  final double idealWeight;

  /// 每日推荐摄入热量
  final double caloriePlan;

  final double carbPercent;
  final double proteinPercent;
  final double fatPercent;

  final String region;
  final String language;

  /// 0 公制 / 1 英制
  final int unitType;

  final int aiLeftTimes;

  /// AI 电量
  final int aiBattery;

  final int integral;
  final int signDays;

  final bool guideDone;
  final bool privacyAgreed;

  bool get isLogin => token.isNotEmpty && userId > 0;
  bool get isVip => vipType > 0;

  static const User empty = User();

  factory User.fromJson(Map<String, dynamic> j) => User(
        userId: j.intOf('userId'),
        userName: j.strOf('userName'),
        userHead: j.strOf('userHead'),
        avatarUrl: j.strOf('avatarUrl'),
        phone: j.strOf('phone', j.strOf('userPhoneNumber')),
        email: j.strOf('email', j.strOf('userEmail')),
        token: j.strOf('token'),
        sex: j.intOf('userSex', j.intOf('sex', j.intOf('gender'))),
        birth: j.strOf('userBirth', j.strOf('birth')),
        height: j.doubleOf('height'),
        weight: j.doubleOf('weight'),
        targetWeight: j.doubleOf('targetWeight'),
        vipType: j.intOf('userVipType', j.intOf('vipType')),
        vipEndTime: j.strOf('vipEndTime'),
        fitnessLevel: j.intOf('userFitnessLevel'),
        sportsLevel: j.intOf('userSportsLevel'),
        bmi: j.doubleOf('bmi'),
        bodyFatRate: j.doubleOf('bodyFatRate', j.doubleOf('fatRate')),
        idealWeight: j.doubleOf('idealWeight'),
        caloriePlan: j.doubleOf('caloriePlan', j.doubleOf('calorieTarget')),
        carbPercent: j.doubleOf('carbPercent', 0.56),
        proteinPercent: j.doubleOf('proteinPercent', 0.16),
        fatPercent: j.doubleOf('fatPercent', 0.28),
        region: j.strOf('region', 'CN'),
        language: j.strOf('language', 'zh'),
        unitType: j.intOf('unitType'),
        aiLeftTimes: j.intOf('aiLeftTimes'),
        aiBattery: j.intOf('aiBattery', j.intOf('aiNV')),
        integral: j.intOf('integral', j.intOf('points')),
        signDays: j.intOf('signDays'),
        guideDone: j.boolOf('guideDone'),
        privacyAgreed: j.boolOf('userPrivacy', j.boolOf('privacyAgreed')),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'userId': userId,
        'userName': userName,
        'userHead': userHead,
        'avatarUrl': avatarUrl,
        'phone': phone,
        'email': email,
        'userSex': sex,
        'userBirth': birth,
        'height': height,
        'weight': weight,
        'targetWeight': targetWeight,
        'userVipType': vipType,
        'vipEndTime': vipEndTime,
        'userFitnessLevel': fitnessLevel,
        'userSportsLevel': sportsLevel,
        'bmi': bmi,
        'bodyFatRate': bodyFatRate,
        'caloriePlan': caloriePlan,
        'carbPercent': carbPercent,
        'proteinPercent': proteinPercent,
        'fatPercent': fatPercent,
        'region': region,
        'language': language,
        'unitType': unitType,
        'aiLeftTimes': aiLeftTimes,
        'aiBattery': aiBattery,
        'integral': integral,
        'signDays': signDays,
        'guideDone': guideDone,
        'userPrivacy': privacyAgreed,
      };

  User copyWith({
    String? userName,
    String? avatarUrl,
    String? token,
    int? sex,
    String? birth,
    double? height,
    double? weight,
    double? targetWeight,
    int? vipType,
    int? fitnessLevel,
    int? sportsLevel,
    double? bmi,
    double? bodyFatRate,
    double? caloriePlan,
    String? region,
    String? language,
    int? unitType,
    int? aiLeftTimes,
    int? aiBattery,
    int? integral,
    int? signDays,
    bool? guideDone,
  }) =>
      User(
        userId: userId,
        userName: userName ?? this.userName,
        userHead: userHead,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        phone: phone,
        email: email,
        token: token ?? this.token,
        sex: sex ?? this.sex,
        birth: birth ?? this.birth,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        targetWeight: targetWeight ?? this.targetWeight,
        vipType: vipType ?? this.vipType,
        vipEndTime: vipEndTime,
        fitnessLevel: fitnessLevel ?? this.fitnessLevel,
        sportsLevel: sportsLevel ?? this.sportsLevel,
        bmi: bmi ?? this.bmi,
        bodyFatRate: bodyFatRate ?? this.bodyFatRate,
        idealWeight: idealWeight,
        caloriePlan: caloriePlan ?? this.caloriePlan,
        carbPercent: carbPercent,
        proteinPercent: proteinPercent,
        fatPercent: fatPercent,
        region: region ?? this.region,
        language: language ?? this.language,
        unitType: unitType ?? this.unitType,
        aiLeftTimes: aiLeftTimes ?? this.aiLeftTimes,
        aiBattery: aiBattery ?? this.aiBattery,
        integral: integral ?? this.integral,
        signDays: signDays ?? this.signDays,
        guideDone: guideDone ?? this.guideDone,
        privacyAgreed: privacyAgreed,
      );
}
