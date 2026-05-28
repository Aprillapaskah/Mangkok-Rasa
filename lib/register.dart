import 'dart:ui';
import 'package:flutter/material.dart';
import 'mangkok_brand_colors.dart';
import 'services/auth_service.dart';
import 'services/store_status_service.dart';
import 'user_role.dart';
import 'widgets/store_closed_view.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isLoading) return;

    final isOpen = await StoreStatusService.fetchIsOpen();
    if (!isOpen) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Restoran tutup. Pendaftaran dinonaktifkan.',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: MangkokBrandColors.orangeDeep,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _auth.register(
        email: _emailController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        role: UserRole.customer,
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun berhasil dibuat. Selamat datang!',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: MangkokBrandColors.orangeDeep,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message,
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: Colors.red.shade800,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: StoreStatusService.streamIsOpen(),
      builder: (context, snap) {
        final isOpen = snap.data ?? true;
        if (!isOpen) {
          return StoreClosedView(
            onBack: () => Navigator.maybePop(context),
          );
        }
        return _buildRegisterForm(context);
      },
    );
  }

  Widget _buildRegisterForm(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/Background_Login.png',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  MangkokBrandColors.black.withValues(alpha: 0.82),
                  MangkokBrandColors.surface.withValues(alpha: 0.94),
                  MangkokBrandColors.black,
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: MangkokBrandColors.cream,
                      onPressed: _isLoading ? null : () => Navigator.maybePop(context),
                    ),
                  ),
                  Image.asset('assets/images/LogoGambar.png', width: 120),
                  const SizedBox(height: 16),
                  const Text(
                    'Buat akun',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: MangkokBrandColors.cream,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lengkapi data di bawah',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color:
                          MangkokBrandColors.cream.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 26,
                          ),
                          decoration: BoxDecoration(
                            color: MangkokBrandColors.card
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: MangkokBrandColors.orange
                                  .withValues(alpha: 0.28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: MangkokBrandColors.orange
                                    .withValues(alpha: 0.08),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _inputField(
                                controller: _emailController,
                                icon: Icons.email_outlined,
                                hint: 'Alamat email',
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                enabled: !_isLoading,
                              ),
                              _inputField(
                                controller: _usernameController,
                                icon: Icons.person_outline_rounded,
                                hint: 'Nama pengguna',
                                textInputAction: TextInputAction.next,
                                enabled: !_isLoading,
                              ),
                              _passwordField(),
                              const SizedBox(height: 26),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: _RegisterGradientButton(
                                  onPressed: _isLoading ? null : _register,
                                  label: _isLoading ? 'Memproses...' : 'Daftar',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required IconData icon,
    required String hint,
    Widget? suffix,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(
        color: MangkokBrandColors.cream.withValues(alpha: 0.2),
      ),
    );
    return InputDecoration(
      prefixIcon: Icon(
        icon,
        color: MangkokBrandColors.cream.withValues(alpha: 0.75),
      ),
      suffixIcon: suffix,
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.cream.withValues(alpha: 0.45),
        fontSize: 14,
      ),
      filled: true,
      fillColor: MangkokBrandColors.black.withValues(alpha: 0.35),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(
          color: MangkokBrandColors.orange,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream,
          fontSize: 14,
        ),
        cursorColor: MangkokBrandColors.orange,
        decoration: _fieldDecoration(icon: icon, hint: hint),
      ),
    );
  }

  Widget _passwordField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: TextField(
        controller: _passwordController,
        enabled: !_isLoading,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _register(),
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream,
          fontSize: 14,
        ),
        cursorColor: MangkokBrandColors.orange,
        decoration: _fieldDecoration(
          icon: Icons.lock_outline_rounded,
          hint: 'Kata sandi',
          suffix: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: MangkokBrandColors.cream.withValues(alpha: 0.75),
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
      ),
    );
  }
}

class _RegisterGradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const _RegisterGradientButton({
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: onPressed == null
                  ? [
                      MangkokBrandColors.orange.withValues(alpha: 0.5),
                      MangkokBrandColors.orangeDeep.withValues(alpha: 0.5),
                    ]
                  : const [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
            ),
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.42),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
