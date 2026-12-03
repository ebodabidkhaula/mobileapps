import 'package:flutter_test/flutter_test.dart';
import 'package:utsebod/data/demo_catalog.dart';
import 'package:utsebod/ecommerce/storefront_screen.dart';
import 'package:utsebod/models/ecommerce_models.dart';

void main() {
  group('StoreState cart calculations', () {
    test('adding items merges quantities and respects product stock', () {
      final store = StoreState();
      final product = demoProducts.first;

      store.add(product);
      store.add(product);

      expect(store.count, 2);
      expect(store.items.single.quantity, 2);

      final limited = Product(
        id: 'limited', name: 'Limited', imageUrl: '', category: 'Test',
        description: 'Test item', price: 10000, stock: 1, rating: 4.0,
      );
      store.add(limited);
      store.add(limited);
      expect(store.quantity(limited), 1);
      store.dispose();
    });

    test('HEMAT10 and DISKON15 apply percentage caps once', () {
      final store = StoreState();
      final camera = demoProducts.firstWhere((p) => p.id == 'camera-06');
      store.add(camera);

      final hemat = demoVouchers.firstWhere((v) => v.code == 'HEMAT10');
      expect(store.apply(hemat), isTrue);
      expect(store.discount, 20000);

      final diskon = demoVouchers.firstWhere((v) => v.code == 'DISKON15');
      expect(store.apply(diskon), isTrue);
      expect(store.discount, 30000);
      expect(store.total, store.subtotal - 30000 + store.shipping);
      store.dispose();
    });

    test('BELANJA100 requires minimum purchase', () {
      final store = StoreState();
      const lowValue = Product(
        id: 'low', name: 'Low value', imageUrl: '', category: 'Test',
        description: 'Test', price: 50000, stock: 5, rating: 4,
      );
      store.add(lowValue);
      final voucher = demoVouchers.firstWhere((v) => v.code == 'BELANJA100');

      expect(store.apply(voucher), isFalse);
      expect(store.voucher, isNull);

      store.add(demoProducts.firstWhere((p) => p.id == 'bottle-08'));
      expect(store.apply(voucher), isTrue);
      expect(store.discount, 15000);
      store.dispose();
    });

    test('GRATISONGKIR discounts shipping and order keeps note snapshot', () {
      final store = StoreState();
      final bottle = demoProducts.firstWhere((p) => p.id == 'bottle-08');
      store.add(bottle);
      store.saveNote('Bungkus dengan rapi');

      final voucher = demoVouchers.firstWhere((v) => v.code == 'GRATISONGKIR');
      expect(store.apply(voucher), isTrue);
      expect(store.shippingDiscount, 10000);
      expect(store.total, store.subtotal + 5000);

      final order = store.finishOrder();
      expect(order.items.single.product.id, bottle.id);
      expect(order.note, 'Bungkus dengan rapi');
      expect(order.voucherCode, 'GRATISONGKIR');
      expect(store.items, isEmpty);
      expect(store.note, isEmpty);
      expect(store.voucher, isNull);
      store.dispose();
    });
  });

  test('formats rupiah using integer thousands separators', () {
    expect(formatRupiah(1234000), 'Rp1.234.000');
    expect(formatRupiah(0), 'Rp0');
  });
}
