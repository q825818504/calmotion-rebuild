import '../network/result.dart';

/// 会员套餐 —— `bean/vip_item.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class VipItem {
  const VipItem({
    this.id = 0,
    this.name = '',
    this.price = 0,
    this.originPrice = 0,
    this.days = 0,
    this.desc = '',
    this.tag = '',
    this.productId = '',
    this.isRecommend = false,
  });

  final int id;
  final String name;
  final double price;
  final double originPrice;
  final int days;
  final String desc;
  final String tag;
  final String productId;
  final bool isRecommend;

  static const VipItem empty = VipItem();

  factory VipItem.fromJson(Map<String, dynamic> j) => VipItem(
        id: j.intOf('id'),
        name: j.strOf('name'),
        price: j.doubleOf('price'),
        originPrice: j.doubleOf('originPrice'),
        days: j.intOf('days'),
        desc: j.strOf('desc'),
        tag: j.strOf('tag'),
        productId: j.strOf('productId'),
        isRecommend: j.boolOf('isRecommend'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
        'originPrice': originPrice,
        'days': days,
        'desc': desc,
        'tag': tag,
        'productId': productId,
        'isRecommend': isRecommend,
      };
}

/// 会员套餐便捷判断（原工程 `vip_item.dart` 中的派生字段）
extension VipItemX on VipItem {
  bool get hasDiscount => originPrice > price;

  int get discountPercent =>
      originPrice <= 0 ? 0 : ((price / originPrice) * 100).round();

  /// 折后省了多少
  double get saved => originPrice > price ? originPrice - price : 0;
}
