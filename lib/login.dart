import 'dart:math';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mangkok_brand_colors.dart';
import 'navigation/role_navigation.dart';
import 'menu_model.dart';
import 'menu_page.dart';
import 'register.dart';
import 'price_format.dart';
import 'services/auth_service.dart';
import 'services/store_status_service.dart';
import 'store_status_scope.dart';
import 'widgets/menu_network_image.dart';
import 'widgets/store_closed_view.dart';

// ─────────────────────────────────────────────
//  Main login page (single unified)
// ─────────────────────────────────────────────

class LoginAsPage extends StatefulWidget {
  const LoginAsPage({super.key});

  @override
  State<LoginAsPage> createState() => _LoginAsPageState();
}

class _LoginAsPageState extends State<LoginAsPage>
    with SingleTickerProviderStateMixin {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ── login → role detect ──────────────────────────────────────
  Future<void> _login() async {
    if (_loading) return;
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (username.isEmpty || password.isEmpty) {
      _snack('Masukkan nama pengguna dan kata sandi.', isError: true);
      return;
    }

    setState(() => _loading = true);

    try {
      // Ambil email dari koleksi usernames
      final usernameDoc = await FirebaseFirestore.instance
          .collection('usernames')
          .doc(username.toLowerCase())
          .get();

      if (!usernameDoc.exists) {
        throw AuthException('Nama pengguna tidak ditemukan.');
      }

      final email = usernameDoc.data()?['email'] as String?;
      final uid = usernameDoc.data()?['uid'] as String?;
      if (email == null || uid == null) {
        throw AuthException('Data akun tidak lengkap. Hubungi admin.');
      }

      // Login ke Firebase Auth
      final cred = await AuthService.signInWithEmail(
        email: email,
        password: password,
      );

      if (cred.user == null) throw AuthException('Login gagal.');

      // Baca role dari Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .get();

      if (!userDoc.exists || !mounted) return;

      final role = userDoc.data()?['role'] as String?;

      if (!mounted) return;

      if (role == null || role.isEmpty) {
        await AuthService().signOut();
        _snack('Peran akun tidak dikenali.', isError: true);
        return;
      }

      final isOpen = await StoreStatusService.fetchIsOpen();
      if (!StoreStatusService.canLoginWithRole(role, isOpen)) {
        await AuthService().signOut();
        _snack(
          'Restoran tutup sementara. Hanya kasir yang dapat masuk.',
          isError: true,
        );
        return;
      }

      // ignore: use_build_context_synchronously
      RoleNavigation.replaceWithRoleHome(context, role);
    } on AuthException catch (e) {
      _snack(e.message, isError: true);
    } catch (e) {
      _snack('Login gagal. Periksa koneksi Anda.', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor:
            isError ? Colors.red.shade800 : MangkokBrandColors.orangeDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // ── build ────────────────────────────────────────────────────
  void _openMenuIfOpen(BuildContext context) {
    if (!StoreStatusScope.isOpenOf(context)) {
      _snack('Restoran tutup. Menu tidak tersedia.', isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MenuPage(orderType: 'pickup'),
      ),
    );
  }

  void _openRegisterIfOpen(BuildContext context) {
    if (!StoreStatusScope.isOpenOf(context)) {
      _snack('Restoran tutup. Pendaftaran dinonaktifkan.', isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
  }

  Future<void> _handleBackPress() async {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ExitAppDialog(),
    );

    if (shouldExit == true && mounted) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = StoreStatusScope.isOpenOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        backgroundColor: MangkokBrandColors.black,
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ── Wallpaper background ──
            Image.asset(
              'assets/images/Background_Login.png',
              fit: BoxFit.cover,
            ),
            // ── Gradient fade overlay ──
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xD0000000),
                    Color(0xA0000000),
                    Color(0xFF0E0E0E),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
            // ── Neon glow top accent ──
            Positioned(
              top: -80,
              left: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      MangkokBrandColors.orange.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -40,
              right: -80,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      MangkokBrandColors.yellow.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // ── Main content (logo pinned, form+menu scrollable) ──
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      // ── PINNED: Logo + judul (tidak ikut scroll) ──
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _Logo(),
                      ),
                      const SizedBox(height: 20),
                      // ── SCROLLABLE: form + tombol + menu andalan ──
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // ── Login card (glassmorphism) ──
                              _LoginCard(
                                usernameCtrl: _usernameCtrl,
                                passwordCtrl: _passwordCtrl,
                                obscure: _obscure,
                                loading: _loading,
                                onToggleObscure: () =>
                                    setState(() => _obscure = !_obscure),
                                onLogin: _login,
                              ),
                              const SizedBox(height: 20),
                              // ── Divider ──
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: MangkokBrandColors.cream
                                          .withValues(alpha: 0.15),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                    child: Text(
                                      'atau',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        color: MangkokBrandColors.cream
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: MangkokBrandColors.cream
                                          .withValues(alpha: 0.15),
                                    ),
                                  ),
                                ],
                              ),
                              if (!isOpen) ...[
                                const SizedBox(height: 12),
                                const StoreClosedView(compact: true),
                                const SizedBox(height: 16),
                              ],
                              if (isOpen) ...[
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: _NeonOutlinedButton(
                                    label: 'Lihat Menu',
                                    icon: Icons.restaurant_menu_rounded,
                                    onPressed: () => _openMenuIfOpen(context),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                _FeaturedMenuSection(),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: _GhostButton(
                                    label: 'Buat Akun Baru',
                                    onPressed: () =>
                                        _openRegisterIfOpen(context),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 28),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Dialog keluar aplikasi
// ─────────────────────────────────────────────

class _ExitAppDialog extends StatelessWidget {
  const _ExitAppDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            decoration: BoxDecoration(
              color: MangkokBrandColors.card.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: MangkokBrandColors.orange.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: MangkokBrandColors.orange.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.exit_to_app_rounded,
                    color: MangkokBrandColors.orange,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Keluar aplikasi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: MangkokBrandColors.cream,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Apakah Anda ingin keluar dari aplikasi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    height: 1.45,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: MangkokBrandColors.cream,
                          side: BorderSide(
                            color: MangkokBrandColors.cream
                                .withValues(alpha: 0.35),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Tidak',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: MangkokBrandColors.orange,
                          foregroundColor: MangkokBrandColors.cream,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Ya, keluar',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Logo widget
// ─────────────────────────────────────────────

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.35),
                blurRadius: 32,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/LogoGambar.png',
            width: 110,
          ),
        ),
        const SizedBox(height: 14),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              MangkokBrandColors.orange,
              MangkokBrandColors.yellow,
              MangkokBrandColors.cream,
            ],
          ).createShader(bounds),
          child: const Text(
            'MANGKOK RASA',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Cita rasa terbaik, satu mangkok',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: MangkokBrandColors.cream.withValues(alpha: 0.5),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Glass login card
// ─────────────────────────────────────────────

class _LoginCard extends StatelessWidget {
  final TextEditingController usernameCtrl;
  final TextEditingController passwordCtrl;
  final bool obscure;
  final bool loading;
  final VoidCallback onToggleObscure;
  final VoidCallback onLogin;

  const _LoginCard({
    required this.usernameCtrl,
    required this.passwordCtrl,
    required this.obscure,
    required this.loading,
    required this.onToggleObscure,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.08),
                blurRadius: 40,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masuk',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: MangkokBrandColors.cream,
                  shadows: [
                    Shadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gunakan username untuk masuk',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 20),
              _FuturisticField(
                controller: usernameCtrl,
                hint: 'Nama pengguna',
                icon: Icons.person_outline_rounded,
                enabled: !loading,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              _FuturisticField(
                controller: passwordCtrl,
                hint: 'Kata sandi',
                icon: Icons.lock_outline_rounded,
                obscure: obscure,
                enabled: !loading,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onLogin(),
                suffix: IconButton(
                  icon: Icon(
                    obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: _NeonGradientButton(
                  label: loading ? 'Memproses...' : 'Masuk',
                  onPressed: loading ? null : onLogin,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Featured menu section (2 random aktif)
// ─────────────────────────────────────────────

class _FeaturedMenuSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('menus')
          .where('aktif', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final docs = List.of(snapshot.data!.docs);
        docs.shuffle(Random());
        final featured = docs.take(2).map((d) {
          return MenuItemModel.fromMap(d.id, d.data());
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Section header ──
            Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        MangkokBrandColors.orange,
                        MangkokBrandColors.yellow,
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Menu Andalan',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: MangkokBrandColors.cream,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: MangkokBrandColors.orange.withValues(alpha: 0.15),
                    border: Border.all(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    'Terbaik',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: MangkokBrandColors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: featured.map((item) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: item == featured.last ? 0 : 10,
                    ),
                    child: _FeaturedMenuCard(item: item),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class _FeaturedMenuCard extends StatelessWidget {
  final MenuItemModel item;

  const _FeaturedMenuCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: MangkokBrandColors.card.withValues(alpha: 0.7),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.25),
            ),
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Image ──
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Stack(
                  children: [
                    MenuNetworkImage(
                      imageUrl: item.image,
                      height: 120,
                      width: double.infinity,
                    ),
                    // Gradient overlay on image
                    Positioned.fill(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xCC000000),
                            ],
                            stops: [0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                    // Grup badge
                    if (item.grupMenu.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: MangkokBrandColors.orange
                                .withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            item.grupMenu,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // ── Info ──
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MangkokBrandColors.cream,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (r) => const LinearGradient(
                            colors: [
                              MangkokBrandColors.orange,
                              MangkokBrandColors.yellow,
                            ],
                          ).createShader(r),
                          child: Text(
                            PriceFormat.rupiah(item.price),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (item.kalori > 0) ...[
                          const Spacer(),
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 11,
                                color: MangkokBrandColors.cream
                                    .withValues(alpha: 0.45),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${item.kalori} kkal',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Futuristic text field
// ─────────────────────────────────────────────

class _FuturisticField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final bool enabled;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _FuturisticField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.enabled = true,
    this.suffix,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscure,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.cream,
        fontSize: 14,
      ),
      cursorColor: MangkokBrandColors.orange,
      decoration: InputDecoration(
        prefixIcon: Icon(icon,
            color: MangkokBrandColors.orange.withValues(alpha: 0.8), size: 20),
        suffixIcon: suffix,
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream.withValues(alpha: 0.35),
          fontSize: 14,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: MangkokBrandColors.cream.withValues(alpha: 0.15),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: MangkokBrandColors.orange,
            width: 1.5,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: MangkokBrandColors.cream.withValues(alpha: 0.07),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Buttons
// ─────────────────────────────────────────────

class _NeonGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _NeonGradientButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: active
                  ? const [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ]
                  : [
                      MangkokBrandColors.orange.withValues(alpha: 0.35),
                      MangkokBrandColors.orangeDeep.withValues(alpha: 0.35),
                    ],
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeonOutlinedButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _NeonOutlinedButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: MangkokBrandColors.orange.withValues(alpha: 0.10),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.55),
              width: 1.4,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: MangkokBrandColors.orange, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: MangkokBrandColors.orange,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _GhostButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: MangkokBrandColors.cream,
        side: BorderSide(
          color: MangkokBrandColors.cream.withValues(alpha: 0.2),
          width: 1.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: Colors.white.withValues(alpha: 0.03),
        padding: EdgeInsets.zero,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
