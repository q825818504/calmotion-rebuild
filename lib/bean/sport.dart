import '../local/json_safe.dart';

/// 运动 —— `bean/sport.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class Sport {
  const Sport({
    this.sportId = 0,
    this.sportName = '',
    this.sportPic = '',
    this.calorie = 0,
    this.sportUnit = '',
    this.isCustom = false,
    this.sportLabels = '',
  });

  final int sportId;
  final String sportName;
  final String sportPic;
  final double calorie;
  final String sportUnit;
  final bool isCustom;
  final String sportLabels;

  static const Sport empty = Sport();

  factory Sport.fromJson(Map<String, dynamic> j) => Sport(
        sportId: j.intOf('sportId'),
        sportName: j.strOf('sportName'),
        sportPic: j.strOf('sportPic'),
        calorie: j.doubleOf('calorie'),
        sportUnit: j.strOf('sportUnit'),
        isCustom: j.boolOf('isCustom'),
        sportLabels: j.strOf('sportLabels'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sportId': sportId,
        'sportName': sportName,
        'sportPic': sportPic,
        'calorie': calorie,
        'sportUnit': sportUnit,
        'isCustom': isCustom,
        'sportLabels': sportLabels,
      };
}
