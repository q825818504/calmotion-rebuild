import '../local/json_safe.dart';

/// 身体数据 —— `bean/body_data.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class BodyData {
  const BodyData({
    this.bodyId = 0,
    this.recordDate = '',
    this.weight = 0,
    this.height = 0,
    this.bmi = 0,
    this.fatRate = 0,
    this.fatMass = 0,
    this.fatFreeMass = 0,
    this.muscleMass = 0,
    this.boneMass = 0,
    this.waterMass = 0,
    this.proteinMass = 0,
    this.visceralFat = 0,
    this.basalMetabolism = 0,
    this.bodyAge = 0,
    this.fattyLiverRisk = 0,
    this.muscleRate = 0,
  });

  final int bodyId;
  final String recordDate;
  final double weight;
  final double height;
  final double bmi;
  final double fatRate;
  final double fatMass;
  final double fatFreeMass;
  final double muscleMass;
  final double boneMass;
  final double waterMass;
  final double proteinMass;
  final int visceralFat;
  final double basalMetabolism;
  final int bodyAge;
  final int fattyLiverRisk;
  final double muscleRate;

  static const BodyData empty = BodyData();

  factory BodyData.fromJson(Map<String, dynamic> j) => BodyData(
        bodyId: j.intOf('bodyId'),
        recordDate: j.strOf('recordDate'),
        weight: j.doubleOf('weight'),
        height: j.doubleOf('height'),
        bmi: j.doubleOf('bmi'),
        fatRate: j.doubleOf('fatRate'),
        fatMass: j.doubleOf('fatMass'),
        fatFreeMass: j.doubleOf('fatFreeMass'),
        muscleMass: j.doubleOf('muscleMass'),
        boneMass: j.doubleOf('boneMass'),
        waterMass: j.doubleOf('waterMass'),
        proteinMass: j.doubleOf('proteinMass'),
        visceralFat: j.intOf('visceralFat'),
        basalMetabolism: j.doubleOf('basalMetabolism'),
        bodyAge: j.intOf('bodyAge'),
        fattyLiverRisk: j.intOf('fattyLiverRisk'),
        muscleRate: j.doubleOf('muscleRate'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'bodyId': bodyId,
        'recordDate': recordDate,
        'weight': weight,
        'height': height,
        'bmi': bmi,
        'fatRate': fatRate,
        'fatMass': fatMass,
        'fatFreeMass': fatFreeMass,
        'muscleMass': muscleMass,
        'boneMass': boneMass,
        'waterMass': waterMass,
        'proteinMass': proteinMass,
        'visceralFat': visceralFat,
        'basalMetabolism': basalMetabolism,
        'bodyAge': bodyAge,
        'fattyLiverRisk': fattyLiverRisk,
        'muscleRate': muscleRate,
      };
}
