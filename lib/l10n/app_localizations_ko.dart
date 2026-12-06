import 'app_localizations_zh.dart';

/// 한국어
class AppLocalizationsKo extends AppLocalizationsZh {
  const AppLocalizationsKo(super.locale);

  @override
  String get appName => 'CalMotion';
  @override
  String get cancel => '취소';
  @override
  String get confirm => '확인';
  @override
  String get save => '저장';
  @override
  String get delete => '삭제';
  @override
  String get edit => '편집';
  @override
  String get done => '완료';
  @override
  String get retry => '다시 시도';
  @override
  String get loading => '불러오는 중…';
  @override
  String get noData => '데이터가 없습니다';
  @override
  String get search => '검색';
  @override
  String get close => '닫기';

  @override
  String get kcal => 'kcal';
  @override
  String get gram => 'g';
  @override
  String get milliliter => 'ml';
  @override
  String get kilogram => 'kg';
  @override
  String get centimeter => 'cm';

  @override
  String get tabHome => '홈';
  @override
  String get tabRecipe => '레시피';
  @override
  String get tabFasting => '단식';
  @override
  String get tabMe => '마이';

  @override
  String get breakfast => '아침';
  @override
  String get lunch => '점심';
  @override
  String get dinner => '저녁';
  @override
  String get snack => '간식';
  @override
  String get addFood => '음식 추가';
  @override
  String get addSport => '운동 추가';
  @override
  String get addWater => '물 기록';
  @override
  String get fastingStart => '단식 시작';
  @override
  String get fastingEnd => '단식 종료';
  @override
  String get fastingElapsed => '단식 경과';
}
