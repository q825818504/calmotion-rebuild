import 'app_localizations_zh.dart';

/// English — 关键文案取自 `libapp.so` 中的英文串
/// （"AI estimate only. May be inaccurate—adjust as needed" 等）。
class AppLocalizationsEn extends AppLocalizationsZh {
  const AppLocalizationsEn(super.locale);

  @override
  String get appName => 'CalMotion';
  @override
  String get cancel => 'Cancel';
  @override
  String get confirm => 'Confirm';
  @override
  String get save => 'Save';
  @override
  String get delete => 'Delete';
  @override
  String get edit => 'Edit';
  @override
  String get done => 'Done';
  @override
  String get retry => 'Retry';
  @override
  String get loading => 'Loading…';
  @override
  String get networkError =>
      'Network error. Please turn off VPN and keep the connection stable.';
  @override
  String get noData => 'No data';
  @override
  String get search => 'Search';
  @override
  String get more => 'More';
  @override
  String get close => 'Close';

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
  String get tabHome => 'Home';
  @override
  String get tabRecipe => 'Recipe';
  @override
  String get tabAi => 'AI';
  @override
  String get tabFasting => 'Fasting';
  @override
  String get tabMe => 'Me';

  @override
  String get todayIntake => 'Today';
  @override
  String get budget => 'Budget';
  @override
  String get consumed => 'Consumed';
  @override
  String get remaining => 'Remaining';
  @override
  String get breakfast => 'Breakfast';
  @override
  String get lunch => 'Lunch';
  @override
  String get dinner => 'Dinner';
  @override
  String get snack => 'Snack';
  @override
  String get addFood => 'Add food';
  @override
  String get addSport => 'Add exercise';
  @override
  String get addWater => 'Add water';
  @override
  String get carbohydrate => 'Carbs';
  @override
  String get protein => 'Protein';
  @override
  String get fat => 'Fat';

  @override
  String get fastingStart => 'Start fasting';
  @override
  String get fastingEnd => 'End fasting';
  @override
  String get fastingElapsed => 'Fasting for';
  @override
  String get fastingPlan => 'Fasting plan';

  @override
  String get aiBatteryLow =>
      'Not enough AI battery. Upgrade to Premium for monthly token quota and the industry-leading AI Health Agent.';
  @override
  String get aiInputHint => 'Tell me what you ate today…';

  @override
  String get loginByPhone => 'Sign in with phone';
  @override
  String get phoneNumber => 'Phone number';
  @override
  String get smsCode => 'Verification code';
  @override
  String get getSmsCode => 'Get code';

}
