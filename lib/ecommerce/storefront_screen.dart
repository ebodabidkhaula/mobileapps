import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/demo_catalog.dart';
import '../models/ecommerce_models.dart';

const p = Color(0xFFEE5A24);
const pd = Color(0xFFC0410F);
const accent = Color(0xFFFFB300);
const ink = Color(0xFF212121);
const muted = Color(0xFF757575);
const line = Color(0xFFE8E8E8);
const canvas = Color(0xFFF6F6F6);

class StoreState extends ChangeNotifier {
  final Map<String, CartItem> _cart = {};
  final Set<String> _saved = {};
  Voucher? voucher;
  String note = '';
  List<CartItem> get items => List.unmodifiable(_cart.values);
  int get count => _cart.values.fold(0, (a, b) => a + b.quantity);
  int get subtotal => _cart.values.fold(0, (a, b) => a + b.subtotal);
  int get shipping => _cart.isEmpty ? 0 : 15000;
  int get discount => voucher?.productDiscount(subtotal) ?? 0;
  int get shippingDiscount => voucher?.shippingDiscount(shipping) ?? 0;
  int get total =>
      math.max(0, subtotal - discount + shipping - shippingDiscount).toInt();
  int quantity(Product product) => _cart[product.id]?.quantity ?? 0;
  bool saved(Product product) => _saved.contains(product.id);

  void add(Product product) {
    final q = quantity(product);
    if (q >= product.stock) return;
    _cart[product.id] = CartItem(product: product, quantity: q + 1);
    notifyListeners();
  }

  void change(Product product, int delta) {
    final item = _cart[product.id];
    if (item == null) return;
    final next = item.quantity + delta;
    if (next <= 0) {
      _cart.remove(product.id);
    } else if (next <= product.stock) {
      _cart[product.id] = item.copyWith(quantity: next);
    }
    _validateVoucher();
    notifyListeners();
  }

  void remove(Product product) {
    _cart.remove(product.id);
    _validateVoucher();
    notifyListeners();
  }

  void toggleSaved(Product product) {
    if (!_saved.add(product.id)) _saved.remove(product.id);
    notifyListeners();
  }

  bool apply(Voucher value) {
    if (_cart.isEmpty || !value.isEligible(subtotal)) return false;
    voucher = value;
    notifyListeners();
    return true;
  }

  void clearVoucher() {
    voucher = null;
    notifyListeners();
  }

  void saveNote(String value) {
    note = value.trim();
    notifyListeners();
  }

  void _validateVoucher() {
    if (_cart.isEmpty || (voucher != null && !voucher!.isEligible(subtotal))) {
      voucher = null;
    }
  }

  Order finishOrder() {
    if (_cart.isEmpty) throw StateError('Keranjang kosong');
    final order = Order(
      id: 'RM${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      createdAt: DateTime.now(),
      items: List.unmodifiable(_cart.values),
      subtotal: subtotal,
      voucherCode: voucher?.code,
      productDiscount: discount,
      shippingFee: shipping,
      shippingDiscount: shippingDiscount,
      total: total,
      note: note,
    );
    _cart.clear();
    voucher = null;
    note = '';
    notifyListeners();
    return order;
  }
}

class StorefrontScreen extends StatefulWidget {
  const StorefrontScreen({
    super.key,
    this.username = 'Pengguna',
    this.onLogout,
  });

  final String username;
  final VoidCallback? onLogout;

  @override
  State<StorefrontScreen> createState() => _StorefrontScreenState();
}

class _StorefrontScreenState extends State<StorefrontScreen>
    with TickerProviderStateMixin {
  final store = StoreState();
  final cartKey = GlobalKey();
  final search = TextEditingController();
  late final AnimationController fly;
  late final AnimationController bounce;
  OverlayEntry? flyEntry;
  int tab = 0;
  String category = 'Semua';
  bool loading = false;
  Duration remaining = const Duration(hours: 3, minutes: 59, seconds: 59);
  Timer? timer;

  List<String> get categories => [
    'Semua',
    ...demoProducts.map((e) => e.category).toSet(),
  ];
  List<Product> get filtered => demoProducts.where((e) {
    final q = search.text.toLowerCase().trim();
    return (q.isEmpty ||
            e.name.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q)) &&
        (category == 'Semua' || category == e.category);
  }).toList();

  @override
  void initState() {
    super.initState();
    fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      lowerBound: .88,
      upperBound: 1.12,
    );
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && remaining.inSeconds > 0) {
        setState(() => remaining -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    flyEntry?.remove();
    timer?.cancel();
    fly.dispose();
    bounce.dispose();
    search.dispose();
    store.dispose();
    super.dispose();
  }

  Future<void> addAnimated(Product product, BuildContext source) async {
    if (store.quantity(product) >= product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok produk sudah mencapai batas.')),
      );
      return;
    }
    final a = source.findRenderObject() as RenderBox?;
    final b = cartKey.currentContext?.findRenderObject() as RenderBox?;
    if (a == null || b == null) {
      store.add(product);
      showAdded(product);
      return;
    }
    final start = a.localToGlobal(Offset(a.size.width / 2, a.size.height / 2));
    final end = b.localToGlobal(Offset(b.size.width / 2, b.size.height / 2));
    flyEntry?.remove();
    fly.reset();
    flyEntry = OverlayEntry(
      builder: (_) => AnimatedBuilder(
        animation: fly,
        builder: (_, _) {
          final t = Curves.easeInOutCubic.transform(fly.value);
          final x = start.dx + (end.dx - start.dx) * t;
          final y =
              start.dy + (end.dy - start.dy) * t - math.sin(t * math.pi) * 65;
          final s = 1 - .6 * t;
          return Positioned(
            left: x - 25 * s,
            top: y - 25 * s,
            child: IgnorePointer(
              child: Opacity(
                opacity: (1 - .25 * t).clamp(0.0, 1.0).toDouble(),
                child: Transform.scale(
                  scale: s,
                  child: Material(
                    elevation: 10,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: _Image(url: product.imageUrl),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    Overlay.of(context).insert(flyEntry!);
    store.add(product);
    await fly.forward();
    if (!mounted) return;
    flyEntry?.remove();
    flyEntry = null;
    bounce.forward(from: .88).then((_) {
      if (mounted) bounce.reverse();
    });
    showAdded(product);
  }

  void showAdded(Product product) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          backgroundColor: ink,
          content: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: _Image(url: product.imageUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Berhasil ditambahkan',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${formatRupiah(product.finalPrice)} · Qty ${store.quantity(product)}',
                      style: const TextStyle(
                        color: Color(0xFFFFC6A8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'LIHAT KERANJANG',
            textColor: const Color(0xFFFFB985),
            onPressed: () {
              final storeRoute = ModalRoute.of(context);
              Navigator.of(context).popUntil((route) => route == storeRoute);
              if (mounted) setState(() => tab = 2);
            },
          ),
        ),
      );
  }

  void openDetail(Product product, {String source = 'catalog'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: product,
          store: store,
          heroTag: '$source-${product.id}',
          add: (ctx) => addAnimated(product, ctx),
        ),
      ),
    );
  }

  Future<void> refresh() async {
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([store, bounce]),
    builder: (_, _) => Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ruangmart',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: -.7,
              ),
            ),
            Text(
              tab == 0
                  ? 'Hai, ${widget.username} · Temukan barang favoritmu'
                  : tab == 1
                  ? 'Produk tersimpan'
                  : 'Belanjaan kamu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => tab = 1),
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Transform.scale(
              scale: bounce.value,
              child: IconButton(
                key: cartKey,
                tooltip: 'Keranjang',
                onPressed: () => setState(() => tab = 2),
                icon: Badge(
                  label: Text(store.count.toString()),
                  isLabelVisible: store.count > 0,
                  backgroundColor: p,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Akun',
            onSelected: (value) {
              if (value == 'logout') widget.onLogout?.call();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  'Masuk sebagai\n${widget.username}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 18),
                    SizedBox(width: 9),
                    Text('Keluar'),
                  ],
                ),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.only(right: 14),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFFFE6DB),
                child: Icon(Icons.person_rounded, color: p, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: tab, children: [home(), wishlist(), cart()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE6DB),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text(store.count.toString()),
              isLabelVisible: store.count > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag_rounded),
            label: 'Keranjang',
          ),
        ],
      ),
    ),
  );

  Widget home() => RefreshIndicator(
    color: p,
    onRefresh: refresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari produk favoritmu...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: search.text.isEmpty
                    ? const Icon(Icons.tune_rounded)
                    : IconButton(
                        onPressed: () {
                          search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: line),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: saleBanner()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kategori',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  '${categories.length - 1} kategori',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final name = categories[i];
                final selected = category == name;
                return ChoiceChip(
                  label: Text(name),
                  selected: selected,
                  onSelected: (_) => setState(() => category = name),
                  selectedColor: p,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  side: BorderSide(color: selected ? p : line),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 26, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category == 'Semua' ? 'Pilihan untukmu' : category,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${filtered.length} produk',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (loading)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, _) => const _Skeleton(),
                childCount: 4,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: .64,
              ),
            ),
          )
        else if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: _Empty(
              icon: Icons.search_off_rounded,
              title: 'Produk tidak ditemukan',
              subtitle: 'Coba kata kunci atau kategori lain.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
            sliver: SliverLayoutBuilder(
              builder: (_, constraints) {
                final columns = constraints.crossAxisExtent > 680 ? 4 : 2;
                return SliverGrid(
                  delegate: SliverChildBuilderDelegate((_, i) {
                    final product = filtered[i];
                    return ProductCard(
                      product: product,
                      heroTag: 'catalog-${product.id}',
                      wishlisted: store.saved(product),
                      onWishlist: () => store.toggleSaved(product),
                      onAdd: (ctx) => addAnimated(product, ctx),
                      onTap: () => openDetail(product, source: 'catalog'),
                    );
                  }, childCount: filtered.length),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 2 ? .64 : .72,
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );

  Widget saleBanner() {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = two(remaining.inHours);
    final m = two(remaining.inMinutes % 60);
    final s = two(remaining.inSeconds % 60);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23),
          gradient: const LinearGradient(
            colors: [pd, p, Color(0xFFFF8C42)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: p.withValues(alpha: .2),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'FLASH DEAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Harga spesial,\\nuntuk hari ini.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'Berakhir dalam',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                      const SizedBox(width: 7),
                      _Time(value: h),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _Time(value: m),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _Time(value: s),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFFFD18A),
              size: 76,
            ),
          ],
        ),
      ),
    );
  }

  Widget wishlist() {
    final products = demoProducts.where(store.saved).toList();
    if (products.isEmpty) {
      return const _Empty(
        icon: Icons.favorite_border_rounded,
        title: 'Wishlist masih kosong',
        subtitle: 'Simpan produk favorit dengan menekan ikon hati.',
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: .64,
      ),
      itemBuilder: (_, i) {
        final product = products[i];
        return ProductCard(
          product: product,
          heroTag: 'wishlist-${product.id}',
          wishlisted: true,
          onWishlist: () => store.toggleSaved(product),
          onAdd: (ctx) => addAnimated(product, ctx),
          onTap: () => openDetail(product, source: 'wishlist'),
        );
      },
    );
  }

  Widget cart() {
    final items = store.items;
    if (items.isEmpty) {
      return const _Empty(
        icon: Icons.shopping_bag_outlined,
        title: 'Keranjangmu masih kosong',
        subtitle: 'Yuk, temukan produk yang kamu suka dan mulai belanja.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            const Text(
              'Keranjang belanja',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            Text(
              '${store.count} barang',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...items.map(
          (item) => _CartItem(
            key: ValueKey(item.product.id),
            item: item,
            increase: () => store.change(item.product, 1),
            decrease: () => store.change(item.product, -1),
            remove: () => store.remove(item.product),
            open: () => openDetail(item.product, source: 'cart'),
          ),
        ),
        _InfoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ringkasan belanja',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              const SizedBox(height: 13),
              _Price(
                label: 'Subtotal produk',
                value: formatRupiah(store.subtotal),
              ),
              const SizedBox(height: 7),
              _Price(
                label: 'Ongkos kirim',
                value: formatRupiah(store.shipping),
              ),
              if (store.voucher != null) ...[
                const SizedBox(height: 7),
                _Price(
                  label: 'Diskon ${store.voucher!.code}',
                  value:
                      '-${formatRupiah(store.discount + store.shippingDiscount)}',
                  color: Colors.green,
                ),
              ],
              const Divider(height: 22),
              _Price(
                label: 'Total sementara',
                value: formatRupiah(store.total),
                total: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CheckoutPage(store: store)),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: p,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            'Lanjut ke Checkout · ${formatRupiah(store.total)}',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.heroTag,
    required this.wishlisted,
    required this.onWishlist,
    required this.onAdd,
    required this.onTap,
  });
  final Product product;
  final String heroTag;
  final bool wishlisted;
  final VoidCallback onWishlist;
  final ValueChanged<BuildContext> onAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag,
                  child: _Image(url: product.imageUrl),
                ),
                if (product.isOnSale)
                  Positioned(
                    left: 9,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '-${product.discountPercent}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 7,
                  top: 7,
                  child: Material(
                    color: Colors.white.withValues(alpha: .94),
                    shape: const CircleBorder(),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onWishlist,
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          wishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          key: ValueKey(wishlisted),
                          size: 19,
                          color: wishlisted ? p : ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 9,
                      color: muted,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      height: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: accent, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (product.isOnSale)
                        Text(
                          formatRupiah(product.price),
                          style: const TextStyle(
                            color: muted,
                            fontSize: 9,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    formatRupiah(product.finalPrice),
                    style: const TextStyle(
                      color: pd,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Builder(
                    builder: (ctx) => SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: FilledButton.icon(
                        onPressed: product.stock > 0 ? () => onAdd(ctx) : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: p,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text(
                          'Keranjang',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    required this.store,
    required this.heroTag,
    required this.add,
  });
  final Product product;
  final StoreState store;
  final String heroTag;
  final ValueChanged<BuildContext> add;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, _) => Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: canvas,
        foregroundColor: ink,
        actions: [
          IconButton(
            onPressed: () => store.toggleSaved(product),
            icon: Icon(
              store.saved(product)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: store.saved(product) ? p : ink,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Hero(
              tag: 'product-${product.id}',
              child: AspectRatio(
                aspectRatio: 1.12,
                child: _Image(url: product.imageUrl),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _Tag(text: product.category),
              const Spacer(),
              const Icon(Icons.star_rounded, color: accent),
              Text(
                ' ${product.rating.toStringAsFixed(1)} / 5.0',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(product.finalPrice),
                style: const TextStyle(
                  color: pd,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (product.isOnSale) ...[
                const SizedBox(width: 9),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    formatRupiah(product.price),
                    style: const TextStyle(
                      color: muted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    'Hemat ${product.discountPercent}%',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          _InfoPanel(
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, color: p),
                const SizedBox(width: 10),
                const Text(
                  'Stok tersedia',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '${product.stock} pcs',
                  style: const TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi produk',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: const TextStyle(color: muted, height: 1.6),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 9, 16, 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: line),
              ),
              child: Text(
                '${store.quantity(product)} di keranjang',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Builder(
                builder: (ctx) => FilledButton.icon(
                  onPressed: product.stock > 0 ? () => add(ctx) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: p,
                    minimumSize: const Size(0, 50),
                  ),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text(
                    'Tambah ke Keranjang',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CartItem extends StatelessWidget {
  const _CartItem({
    super.key,
    required this.item,
    required this.increase,
    required this.decrease,
    required this.remove,
    required this.open,
  });
  final CartItem item;
  final VoidCallback increase, decrease, remove, open;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('dismiss-${item.product.id}'),
    direction: DismissDirection.endToStart,
    onDismissed: (_) => remove(),
    background: Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.only(right: 20),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: const Color(0xFFFFE1D8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(Icons.delete_outline_rounded, color: pd, size: 28),
    ),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: line),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: open,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 86,
                height: 94,
                child: _Image(url: item.product.imageUrl),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatRupiah(item.product.finalPrice),
                  style: const TextStyle(
                    color: pd,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    'Subtotal ${formatRupiah(item.subtotal)}',
                    key: ValueKey(item.subtotal),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    _QtyButton(icon: Icons.remove_rounded, action: decrease),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          item.quantity.toString(),
                          key: ValueKey(item.quantity),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    _QtyButton(icon: Icons.add_rounded, action: increase),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: remove,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: muted,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.store});
  final StoreState store;
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool placing = false, voucherOpen = false;
  final code = TextEditingController();
  final note = TextEditingController();
  StoreState get store => widget.store;

  @override
  void initState() {
    super.initState();
    note.text = store.note;
  }

  @override
  void dispose() {
    code.dispose();
    note.dispose();
    super.dispose();
  }

  void message(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );

  void applyCode(String input) {
    Voucher? found;
    for (final v in demoVouchers) {
      if (v.code == input.trim().toUpperCase()) found = v;
    }
    if (found == null) {
      message('Kode voucher tidak ditemukan.');
    } else if (!found.isEligible(store.subtotal)) {
      message(
        'Minimum belanja ${formatRupiah(found.minimumPurchase)} untuk voucher ini.',
      );
    } else {
      store.apply(found);
      code.clear();
      setState(() => voucherOpen = false);
      message('Voucher ${found.code} berhasil diterapkan.');
    }
  }

  Future<void> editNote() async {
    note.text = store.note;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(sheet).viewInsets.bottom + 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catatan untuk penjual',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan instruksi khusus untuk pesananmu.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: note,
              minLines: 3,
              maxLines: 5,
              maxLength: 250,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Contoh: Tolong bungkus dengan aman...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(sheet, true),
                child: const Text('Simpan catatan'),
              ),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      store.saveNote(note.text);
      if (mounted) {
        setState(() {});
        message('Catatan pesanan tersimpan.');
      }
    }
  }

  Future<void> placeOrder() async {
    if (placing || store.items.isEmpty) return;
    setState(() => placing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final order = store.finishOrder();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, a, _) => OrderSuccessPage(order: order),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .06),
              end: Offset.zero,
            ).animate(a),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, _) => Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: canvas,
        foregroundColor: ink,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _InfoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Produk yang dibeli',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 13),
                ...store.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 58,
                            height: 58,
                            child: _Image(url: item.product.imageUrl),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.quantity} × ${formatRupiah(item.product.finalPrice)}',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(item.subtotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InfoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.confirmation_number_outlined, color: p),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Voucher diskon',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => voucherOpen = !voucherOpen),
                      child: Text(voucherOpen ? 'Tutup' : 'Pilih voucher'),
                    ),
                  ],
                ),
                if (store.voucher != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF7ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_offer_rounded,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.voucher!.code,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                store.voucher!.title,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: store.clearVoucher,
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: code,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan kode voucher',
                            isDense: true,
                            prefixIcon: Icon(Icons.sell_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => applyCode(code.text),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(72, 48),
                        ),
                        child: const Text('Pakai'),
                      ),
                    ],
                  ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 260),
                  crossFadeState: voucherOpen
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: Column(
                    children: demoVouchers.map((v) {
                      final ok = v.isEligible(store.subtotal);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFFEEE8),
                          child: Icon(
                            Icons.local_offer_rounded,
                            color: p,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          v.code,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                        subtitle: Text(
                          v.description,
                          style: const TextStyle(fontSize: 10),
                        ),
                        trailing: FilledButton.tonal(
                          onPressed: ok ? () => applyCode(v.code) : null,
                          child: Text(ok ? 'Gunakan' : 'Belum'),
                        ),
                      );
                    }).toList(),
                  ),
                  secondChild: const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InfoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_note_rounded, color: p),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Catatan pesanan',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    TextButton(
                      onPressed: editNote,
                      child: Text(store.note.isEmpty ? 'Tambah' : 'Ubah'),
                    ),
                  ],
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: store.note.isEmpty
                      ? const Text(
                          'Belum ada catatan untuk penjual.',
                          key: ValueKey('no-note'),
                          style: TextStyle(color: muted, fontSize: 12),
                        )
                      : Container(
                          key: ValueKey(store.note),
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: canvas,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.format_quote_rounded, color: p),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  store.note,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  store.saveNote('');
                                  note.clear();
                                },
                                icon: const Icon(Icons.close_rounded, size: 17),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InfoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rincian pembayaran',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 13),
                _Price(
                  label: 'Subtotal produk',
                  value: formatRupiah(store.subtotal),
                ),
                const SizedBox(height: 8),
                _Price(
                  label: 'Diskon produk',
                  value: '-${formatRupiah(store.discount)}',
                  color: Colors.green,
                ),
                const SizedBox(height: 8),
                _Price(
                  label: 'Ongkos kirim',
                  value: formatRupiah(store.shipping),
                ),
                const SizedBox(height: 8),
                _Price(
                  label: 'Diskon ongkir',
                  value: '-${formatRupiah(store.shippingDiscount)}',
                  color: Colors.green,
                ),
                const Divider(height: 24),
                _Price(
                  label: 'Total pembayaran',
                  value: formatRupiah(store.total),
                  total: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: placing || store.items.isEmpty ? null : placeOrder,
            style: FilledButton.styleFrom(
              backgroundColor: p,
              minimumSize: const Size.fromHeight(55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: placing
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 23,
                      height: 23,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      key: ValueKey('ready'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline_rounded, size: 17),
                        SizedBox(width: 8),
                        Text(
                          'Buat Pesanan',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 9),
          const Center(
            child: Text(
              'Transaksi simulasi · Tidak ada pembayaran sungguhan',
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ),
        ],
      ),
    ),
  );
}

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.order});
  final Order order;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Text('Pesanan berhasil'),
      backgroundColor: canvas,
      foregroundColor: ink,
    ),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: .2, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F5E9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: .12),
                      blurRadius: 25,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF219653),
                  size: 64,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Pesanan dibuat!',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Terima kasih. Pesanan demo kamu berhasil dicatat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, height: 1.5),
            ),
            const SizedBox(height: 22),
            _InfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NOMOR PESANAN',
                    style: TextStyle(
                      color: muted,
                      letterSpacing: 1,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '#${order.id}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Divider(height: 22),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: _Image(url: item.product.imageUrl),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${item.product.name}\\n${item.quantity} barang',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 18),
                  _Price(
                    label: 'Total pembayaran',
                    value: formatRupiah(order.total),
                    total: true,
                  ),
                  if (order.voucherCode != null) ...[
                    const SizedBox(height: 7),
                    _Price(
                      label: 'Voucher digunakan',
                      value: order.voucherCode!,
                    ),
                  ],
                  if (order.note.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Catatan pesanan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.note,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                style: FilledButton.styleFrom(
                  backgroundColor: p,
                  minimumSize: const Size.fromHeight(54),
                ),
                icon: const Icon(Icons.storefront_rounded),
                label: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Image extends StatelessWidget {
  const _Image({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: BoxFit.cover,
    loadingBuilder: (_, child, progress) =>
        progress == null ? child : const _LoadingImage(),
    errorBuilder: (_, _, _) => Container(
      color: const Color(0xFFF1EFED),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: muted,
        size: 28,
      ),
    ),
  );
}

class _LoadingImage extends StatelessWidget {
  const _LoadingImage();
  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF0EFED),
    alignment: Alignment.center,
    child: const Icon(Icons.photo_outlined, color: Color(0xFFB7B0AA), size: 28),
  );
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: line),
    ),
    child: child,
  );
}

class _Price extends StatelessWidget {
  const _Price({
    required this.label,
    required this.value,
    this.total = false,
    this.color,
  });
  final String label, value;
  final bool total;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: total ? ink : muted,
            fontSize: total ? 13 : 12,
            fontWeight: total ? FontWeight.w900 : FontWeight.w500,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          color: color ?? ink,
          fontSize: total ? 16 : 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.action});
  final IconData icon;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFFFEEE8),
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 28,
        height: 27,
        child: Icon(icon, color: pd, size: 16),
      ),
    ),
  );
}

class _Time extends StatelessWidget {
  const _Time({required this.value});
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      value,
      style: const TextStyle(
        color: pd,
        fontSize: 10,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFFFE9E0),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: pd,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 118,
            height: 118,
            decoration: const BoxDecoration(
              color: Color(0xFFFFEDE5),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: p, size: 54),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, height: 1.5, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _Skeleton extends StatefulWidget {
  const _Skeleton();
  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (_, _) {
      final a =
          .14 +
          (controller.value < .5 ? controller.value : 1 - controller.value) *
              .32;
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: a),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 9,
              width: 70,
              color: Colors.grey.withValues(alpha: a),
            ),
            const SizedBox(height: 8),
            Container(
              height: 12,
              width: 125,
              color: Colors.grey.withValues(alpha: a),
            ),
            const Spacer(),
            Container(
              height: 32,
              decoration: BoxDecoration(
                color: p.withValues(alpha: a),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ],
        ),
      );
    },
  );
}
