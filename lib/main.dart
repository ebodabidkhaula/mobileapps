import 'package:material_ui/material_ui.dart';

import 'ecommerce/storefront_screen.dart';

// ===== TEMA E-COMMERCE =====
const appPrimary = Color(0xFFEE5A24);
const appPrimaryDark = Color(0xFFC0410F);
const appAccent = Color(0xFFFFB300);
const appBackground = Color(0xFFF6F6F6);
const appSurface = Color(0xFFFFFFFF);
const appInk = Color(0xFF212121);
const appMuted = Color(0xFF757575);
const appBorder = Color(0xFFE8E8E8);
const appMint = Color(0xFFFFEEE6);

class LocalAccountStore {
  static final Map<String, String> accounts = {'admin': 'Admin123'};

  static bool register(String username, String password) {
    if (accounts.containsKey(username)) {
      return false;
    }
    accounts[username] = password;
    return true;
  }

  static bool login(String username, String password) {
    return accounts[username] == password;
  }
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) {
    return 'Password harus diisi';
  }
  if (password.length < 6) {
    return 'Password minimal 6 karakter';
  }
  if (!password.contains(RegExp(r'[A-Z]'))) {
    return 'Password harus memiliki huruf kapital';
  }
  if (!password.contains(RegExp(r'[a-z]'))) {
    return 'Password harus memiliki huruf kecil';
  }
  if (!password.contains(RegExp(r'[0-9]'))) {
    return 'Password harus memiliki angka';
  }
  return null;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RuangMart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: appPrimary,
          primary: appPrimary,
          secondary: appAccent,
          surface: appSurface,
        ),
        scaffoldBackgroundColor: appBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: appPrimary,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            foregroundColor: Colors.white,
            backgroundColor: appPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 52),
            foregroundColor: appPrimary,
            side: const BorderSide(color: appPrimary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: appSurface,
          contentPadding: const EdgeInsets.all(18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: appBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: appPrimary, width: 1.5),
          ),
        ),
        cardTheme: CardThemeData(
          color: appSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: appBorder),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan password harus diisi!')),
      );
      return;
    }

    if (!LocalAccountStore.login(username, password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Username atau password tidak sesuai. Silakan daftar terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (routeContext) => StorefrontScreen(
          username: username,
          onLogout: () => navigator.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const LoginScreen(),
            ),
            (route) => false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo
                Container(
                  width: 80,
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [appPrimary, appPrimaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: appPrimary.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    size: 42,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: appMint,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'BELANJA HEMAT  •  GRATIS ONGKIR',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: appPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Mau belanja apa hari ini?',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700, color: appInk),
                ),

                const SizedBox(height: 8),

                Text(
                  'Silakan login untuk melanjutkan '
                  'ke RuangMart untuk mulai berbelanja.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),

                const SizedBox(height: 32),

                // Username
                Text(
                  'Username',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: usernameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan username',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),

                const SizedBox(height: 20),

                // Password
                Text(
                  'Password',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => login(),
                  decoration: InputDecoration(
                    hintText: 'Masukkan password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Tombol Login
                FilledButton.icon(
                  onPressed: login,
                  icon: const Icon(Icons.login_rounded),
                  label: const Text(
                    'Login',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),

                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: () async {
                    final message = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                    if (message != null && context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
                  icon: const Icon(Icons.person_add_alt_rounded),
                  label: const Text('Daftar Akun Baru'),
                ),

                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TransferDataInputPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text('Aplikasi Transfer Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransferDataInputPage extends StatefulWidget {
  const TransferDataInputPage({super.key});

  @override
  State<TransferDataInputPage> createState() => _TransferDataInputPageState();
}

class _TransferDataInputPageState extends State<TransferDataInputPage> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _transferData() {
    FocusScope.of(context).unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TransferDataResultPage(text: _textController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Data')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: appMint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Masukkan Data',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 8),

                Text(
                  'Tulis teks yang ingin ditransfer.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),

                const SizedBox(height: 24),

                TextField(
                  key: const Key('transfer-data-input'),
                  controller: _textController,
                  minLines: 4,
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan teks apa saja',
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 64),
                      child: Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _transferData,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Transfer Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransferDataResultPage extends StatelessWidget {
  const TransferDataResultPage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Transfer')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: appMint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Data Berhasil Ditransfer',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 8),

                Text(
                  'Berikut teks yang Anda transfer:',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),

                const SizedBox(height: 24),

                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SelectableText(
                      text,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (!LocalAccountStore.register(username, password)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Username sudah digunakan')));
      return;
    }

    Navigator.pop(context, 'Akun berhasil didaftarkan. Silakan login.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Buat akun baru',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Akun disimpan sementara selama aplikasi berjalan.',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: appMuted),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      final username = value?.trim() ?? '';
                      if (username.isEmpty) {
                        return 'Username harus diisi';
                      }
                      if (username.length < 3) {
                        return 'Username minimal 3 karakter';
                      }
                      if (LocalAccountStore.accounts.containsKey(username)) {
                        return 'Username sudah digunakan';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: validatePassword,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmation,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _register(),
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi Password',
                      prefixIcon: const Icon(Icons.lock_reset_rounded),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureConfirmation = !_obscureConfirmation;
                          });
                        },
                        icon: Icon(
                          _obscureConfirmation
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Konfirmasi password harus diisi';
                      }
                      if (value != _passwordController.text) {
                        return 'Konfirmasi password tidak sama';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _register,
                    icon: const Icon(Icons.person_add_alt_rounded),
                    label: const Text('Daftar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FirstPage extends StatelessWidget {
  final String username;

  const FirstPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [appPrimaryDark, appPrimary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: appPrimary.withValues(alpha: 0.22),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_offer_rounded,
                          color: Color(0xFFFFE082),
                          size: 17,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'HALO, SELAMAT BERBELANJA',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      username,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pilih salah satu untuk mulai mencoba.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // TOKO E-COMMERCE UTAMA
              _FeatureCard(
                icon: Icons.storefront_rounded,
                title: 'Mulai Belanja',
                subtitle: 'Jelajahi produk, wishlist, keranjang, voucher, dan checkout.',
                buttonText: 'Buka RuangMart',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StorefrontScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // MENU 1: KERANJANG BELANJA
              _FeatureCard(
                icon: Icons.shopping_cart_rounded,
                title: 'Keranjang Belanja',
                subtitle: 'Lihat produk terbang masuk ke keranjang.',
                buttonText: 'Pergi ke Halaman Kedua',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SecondPage()),
                  );
                },
              ),

              const SizedBox(height: 16),

              // MENU 2: CATATAN PESANAN
              _FeatureCard(
                icon: Icons.receipt_long_rounded,
                title: 'Catatan Pesanan',
                subtitle: 'Tulis catatan dan lihat muncul dengan animasi.',
                buttonText: 'Pergi ke Halaman Ketiga',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ThirdPage()),
                  );
                },
              ),

              const SizedBox(height: 16),

              // MENU 3: FLASH SALE
              _FeatureCard(
                icon: Icons.bolt_rounded,
                title: 'Flash Sale',
                subtitle: 'Aktifkan diskon dan simpan ke wishlist.',
                buttonText: 'Lihat Flash Sale',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ShapeAnimationPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: appMint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: colorScheme.primary),
            ),

            const SizedBox(height: 18),

            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 6),

            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: appMuted),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== ANIMASI 1: PRODUK TERBANG KE KERANJANG =====
class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  int _count = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addToCart() async {
    if (_controller.isAnimating) return;
    await _controller.forward(from: 0);
    if (!mounted) return;
    setState(() => _count++);
    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    final fly = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Belanja')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tambah ke keranjang',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tekan tombol untuk memasukkan produk.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 280,
                  height: 220,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final bounce = _controller.value > 0.8
                          ? (1 - _controller.value) * 5
                          : 0.0;
                      return Stack(
                        children: [
                          // Keranjang (membal saat produk tiba)
                          Positioned(
                            right: 20,
                            top: 20,
                            child: Transform.scale(
                              scale: 1 + 0.25 * bounce,
                              child: Badge(
                                label: Text('$_count'),
                                isLabelVisible: _count > 0,
                                backgroundColor: appAccent,
                                textColor: appInk,
                                child: const Icon(
                                  Icons.shopping_cart_rounded,
                                  size: 72,
                                  color: appPrimary,
                                ),
                              ),
                            ),
                          ),
                          // Produk terbang
                          Positioned(
                            left: 20 + 160 * fly.value,
                            bottom: 20 + 110 * fly.value,
                            child: Opacity(
                              opacity: 1 - 0.7 * fly.value,
                              child: Transform.scale(
                                scale: 1 - 0.5 * fly.value,
                                child: const Icon(
                                  Icons.inventory_2_rounded,
                                  size: 56,
                                  color: appAccent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _addToCart,
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Tambah ke Keranjang'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== ANIMASI 2: CATATAN PESANAN (SLIDE + FADE) =====
class ThirdPage extends StatefulWidget {
  const ThirdPage({super.key});

  @override
  State<ThirdPage> createState() => _ThirdPageState();
}

class _ThirdPageState extends State<ThirdPage> {
  final TextEditingController _controller = TextEditingController();

  String _inputText = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitInput() {
    setState(() {
      _inputText = _controller.text.trim();
    });

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Pesanan')),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: appMint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.edit_note_rounded,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Tulis catatan pesanan',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 8),

                Text(
                  'Tulis catatan untuk penjual, lalu tampilkan.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),

                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: warna merah, ukuran L...',
                    alignLabelWithHint: true,
                  ),
                  onSubmitted: (_) => _submitInput(),
                ),

                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _submitInput,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Tampilkan catatan'),
                ),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _inputText.isEmpty
                      ? const SizedBox.shrink(key: ValueKey('kosong'))
                      : Card(
                          key: ValueKey(_inputText),
                          margin: const EdgeInsets.only(top: 24),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const Icon(
                              Icons.receipt_long_rounded,
                              color: appPrimary,
                            ),
                            title: const Text(
                              'CATATAN PESANAN',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: appPrimary,
                                letterSpacing: 1.2,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _inputText,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ),
                        ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== ANIMASI 3: FLASH SALE + WISHLIST =====
class ShapeAnimationPage extends StatefulWidget {
  const ShapeAnimationPage({super.key});

  @override
  State<ShapeAnimationPage> createState() => _ShapeAnimationPageState();
}

class _ShapeAnimationPageState extends State<ShapeAnimationPage> {
  bool flashSale = false;
  bool wishlist = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flash Sale')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Diskon Kilat',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Aktifkan flash sale dan simpan produk ke wishlist.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: appMuted),
                ),
                const SizedBox(height: 40),

                // Badge diskon: berputar + membesar
                AnimatedRotation(
                  turns: flashSale ? 1 : 0,
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeInOutBack,
                  child: AnimatedScale(
                    scale: flashSale ? 1.2 : 0.9,
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.elasticOut,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        color: flashSale ? appPrimary : appAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (flashSale ? appPrimary : appAccent)
                                .withValues(alpha: 0.3),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        flashSale ? '70%\nOFF' : '10%\nOFF',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Wishlist: ikon hati berganti dengan efek skala
                IconButton(
                  iconSize: 44,
                  tooltip: 'Wishlist',
                  onPressed: () => setState(() => wishlist = !wishlist),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      wishlist
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(wishlist),
                      color: appPrimary,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: () => setState(() => flashSale = !flashSale),
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(
                    flashSale ? 'Akhiri Flash Sale' : 'Mulai Flash Sale',
                  ),
                ),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
