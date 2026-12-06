import '../network/result.dart';

/// 收货地址 —— `bean/my_address.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class MyAddress {
  const MyAddress({
    this.addressId = 0,
    this.name = '',
    this.phone = '',
    this.province = '',
    this.city = '',
    this.district = '',
    this.detail = '',
    this.isDefault = false,
    this.postCode = '',
  });

  final int addressId;
  final String name;
  final String phone;
  final String province;
  final String city;
  final String district;
  final String detail;
  final bool isDefault;
  final String postCode;

  static const MyAddress empty = MyAddress();

  factory MyAddress.fromJson(Map<String, dynamic> j) => MyAddress(
        addressId: j.intOf('addressId'),
        name: j.strOf('name'),
        phone: j.strOf('phone'),
        province: j.strOf('province'),
        city: j.strOf('city'),
        district: j.strOf('district'),
        detail: j.strOf('detail'),
        isDefault: j.boolOf('isDefault'),
        postCode: j.strOf('postCode'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'addressId': addressId,
        'name': name,
        'phone': phone,
        'province': province,
        'city': city,
        'district': district,
        'detail': detail,
        'isDefault': isDefault,
        'postCode': postCode,
      };
}
