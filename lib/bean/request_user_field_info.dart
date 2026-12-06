import '../local/json_safe.dart';

/// 动态用户字段 —— `bean/request_user_field_info.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class UserFieldInfo {
  const UserFieldInfo({
    this.fieldKey = '',
    this.fieldName = '',
    this.fieldType = 0,
    this.required = false,
    this.value = '',
    this.unit = '',
    this.options = '',
    this.placeholder = '',
  });

  final String fieldKey;
  final String fieldName;
  final int fieldType;
  final bool required;
  final String value;
  final String unit;
  final String options;
  final String placeholder;

  static const UserFieldInfo empty = UserFieldInfo();

  factory UserFieldInfo.fromJson(Map<String, dynamic> j) => UserFieldInfo(
        fieldKey: j.strOf('fieldKey'),
        fieldName: j.strOf('fieldName'),
        fieldType: j.intOf('fieldType'),
        required: j.boolOf('required'),
        value: j.strOf('value'),
        unit: j.strOf('unit'),
        options: j.strOf('options'),
        placeholder: j.strOf('placeholder'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fieldKey': fieldKey,
        'fieldName': fieldName,
        'fieldType': fieldType,
        'required': required,
        'value': value,
        'unit': unit,
        'options': options,
        'placeholder': placeholder,
      };
}
