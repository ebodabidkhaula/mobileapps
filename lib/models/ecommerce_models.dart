import 'package:flutter/foundation.dart';

enum VoucherType { percentage, fixed, shipping }

@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.price,
    required this.stock,
    required this.rating,
    this.discountPrice,
  });

  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String description;
  final int price;
  final int? discountPrice;
  final int stock;
  final double rating;

  int get finalPrice =>
      discountPrice != null && discountPrice! < price ? discountPrice! : price;

  int get discountPercent =>
      finalPrice < price ? ((price - finalPrice) * 100 / price).round() : 0;

  bool get isOnSale => discountPercent > 0;
}

@immutable
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  int get subtotal => product.finalPrice * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

@immutable
class Voucher {
  const Voucher({
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    this.percentage = 0,
    this.amount = 0,
    this.maximumDiscount,
    this.minimumPurchase = 0,
  });

  final String code;
  final String title;
  final String description;
  final VoucherType type;
  final int percentage;
  final int amount;
  final int? maximumDiscount;
  final int minimumPurchase;

  bool isEligible(int subtotal) => subtotal >= minimumPurchase;

  int productDiscount(int subtotal) {
    if (!isEligible(subtotal)) return 0;
    switch (type) {
      case VoucherType.percentage:
        final calculated = (subtotal * percentage / 100).floor();
        return maximumDiscount == null
            ? calculated
            : calculated.clamp(0, maximumDiscount!).toInt();
      case VoucherType.fixed:
        return amount.clamp(0, subtotal).toInt();
      case VoucherType.shipping:
        return 0;
    }
  }

  int shippingDiscount(int shippingFee) {
    if (type != VoucherType.shipping) return 0;
    return amount.clamp(0, shippingFee).toInt();
  }
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.voucherCode,
    required this.productDiscount,
    required this.shippingFee,
    required this.shippingDiscount,
    required this.total,
    required this.note,
  });

  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final int subtotal;
  final String? voucherCode;
  final int productDiscount;
  final int shippingFee;
  final int shippingDiscount;
  final int total;
  final String note;
}

String formatRupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    buffer.write(digits[index]);
    final remaining = digits.length - index - 1;
    if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
  }
  return 'Rp$buffer';
}
