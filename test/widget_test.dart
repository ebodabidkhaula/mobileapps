import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:utsebod/data/demo_catalog.dart';
import 'package:utsebod/ecommerce/storefront_screen.dart';
import 'package:utsebod/main.dart';
import 'package:utsebod/models/ecommerce_models.dart';

void configurePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('login opens the unified RuangMart storefront directly', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    await tester.pumpWidget(const MyApp());

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Daftar Akun Baru'), findsOneWidget);
    expect(find.text('Aplikasi Transfer Data'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'Admin123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('ruangmart'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Buka RuangMart'), findsNothing);
    expect(find.text('Pilih salah satu untuk mulai mencoba.'), findsNothing);
    expect(find.text('Pergi ke Halaman Kedua'), findsNothing);
    expect(find.text('Lihat Flash Sale'), findsNothing);

    await tester.tap(find.byTooltip('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('transfer data feature remains accessible from login', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Aplikasi Transfer Data'));
    await tester.tap(find.text('Aplikasi Transfer Data'));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan Data'), findsOneWidget);
    expect(find.byKey(const Key('transfer-data-input')), findsOneWidget);
  });

  group('StoreState cart calculations', () {
    test('adding merges quantities and respects stock', () {
      final store = StoreState();
      final product = demoProducts.first;

      store.add(product);
      store.add(product);

      expect(store.count, 2);
      expect(store.items.single.quantity, 2);

      const limited = Product(
        id: 'limited',
        name: 'Limited',
        imageUrl: '',
        category: 'Test',
        description: 'Test item',
        price: 10000,
        stock: 1,
        rating: 4,
      );
      store.add(limited);
      store.add(limited);
      expect(store.quantity(limited), 1);
      store.dispose();
    });

    test('percentage vouchers apply their caps without compounding', () {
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

    test('BELANJA100 checks its minimum purchase', () {
      final store = StoreState();
      const lowValue = Product(
        id: 'low',
        name: 'Low value',
        imageUrl: '',
        category: 'Test',
        description: 'Test',
        price: 50000,
        stock: 5,
        rating: 4,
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

    test('GRATISONGKIR and order snapshot retain shipping and note values', () {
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

  test('rupiah formatter inserts Indonesian thousands separators', () {
    expect(formatRupiah(1234000), 'Rp1.234.000');
    expect(formatRupiah(0), 'Rp0');
  });
}
