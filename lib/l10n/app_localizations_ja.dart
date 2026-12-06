import 'app_localizations_zh.dart';

/// 日本語 — 参考 `libapp.so` 中的日文串（BMI 判定、カロリー補記の説明など）。
class AppLocalizationsJa extends AppLocalizationsZh {
  const AppLocalizationsJa(super.locale);

  @override
  String get appName => 'CalMotion';
  @override
  String get cancel => 'キャンセル';
  @override
  String get confirm => '確認';
  @override
  String get save => '保存';
  @override
  String get delete => '削除';
  @override
  String get edit => '編集';
  @override
  String get done => '完了';
  @override
  String get retry => '再読み込み';
  @override
  String get loading => '読み込み中…';
  @override
  String get noData => 'データがありません';
  @override
  String get search => '検索';
  @override
  String get close => '閉じる';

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
  String get tabHome => 'ホーム';
  @override
  String get tabRecipe => 'レシピ';
  @override
  String get tabFasting => '断食';
  @override
  String get tabMe => 'マイ';

  @override
  String get breakfast => '朝食';
  @override
  String get lunch => '昼食';
  @override
  String get dinner => '夕食';
  @override
  String get snack => '間食';
  @override
  String get addFood => '食品を追加';
  @override
  String get addSport => '運動を追加';
  @override
  String get addWater => '水分を記録';
  @override
  String get fastingStart => '断食を開始';
  @override
  String get fastingEnd => '断食を終了';
  @override
  String get fastingElapsed => '断食時間';

  @override
  String get disclaimerBmi =>
      'BMI <18.5は低体重、BMI 18.5~23.9は正常体重、BMI 24.0~27.9は過体重、BMI ≥28は肥満と判定されます。';
  @override
  String get disclaimerRecipe =>
      '本レシピおよび達成効果は可能性の予測であり、医学的助言ではありません。'
      '体調に異変を感じた場合は直ちに中止し、専門医にご相談ください。';
}
