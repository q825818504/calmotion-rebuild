import '../network/result.dart';

/// 积分商品 —— `bean/shop_item.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class IntegralProduct {
  const IntegralProduct({
    this.productId = 0,
    this.productName = '',
    this.productPic = '',
    this.integral = 0,
    this.stock = 0,
    this.desc = '',
    this.isVirtual = false,
    this.status = 0,
  });

  final int productId;
  final String productName;
  final String productPic;
  final int integral;
  final int stock;
  final String desc;
  final bool isVirtual;
  final int status;

  static const IntegralProduct empty = IntegralProduct();

  factory IntegralProduct.fromJson(Map<String, dynamic> j) => IntegralProduct(
        productId: j.intOf('productId'),
        productName: j.strOf('productName'),
        productPic: j.strOf('productPic'),
        integral: j.intOf('integral'),
        stock: j.intOf('stock'),
        desc: j.strOf('desc'),
        isVirtual: j.boolOf('isVirtual'),
        status: j.intOf('status'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'productId': productId,
        'productName': productName,
        'productPic': productPic,
        'integral': integral,
        'stock': stock,
        'desc': desc,
        'isVirtual': isVirtual,
        'status': status,
      };
}
