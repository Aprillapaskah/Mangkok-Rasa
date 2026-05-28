// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'services/auth_service.dart';
import 'user_role.dart';

class KasirTambahKaryawanPage extends StatefulWidget {
  const KasirTambahKaryawanPage({super.key});

  @override
  State<KasirTambahKaryawanPage> createState() =>
      _KasirTambahKaryawanPageState();
}

class _KasirTambahKaryawanPageState extends State<KasirTambahKaryawanPage> {
  final _auth = AuthService();
  final namaLengkapController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final hpController = TextEditingController();

  String selectedRole = 'Kasir';
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    namaLengkapController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    hpController.dispose();
    super.dispose();
  }

  Future<void> _simpanKaryawan() async {
    if (_isLoading) return;

    if (namaLengkapController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: Text(
            'Lengkapi nama, username, email, dan kata sandi',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );
      return;
    }

    final role = UserRole.fromUiLabel(selectedRole);
    if (role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih peran karyawan')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final username = await _auth.createStaffAccount(
        email: emailController.text,
        username: usernameController.text,
        password: passwordController.text,
        role: role,
        displayName: namaLengkapController.text,
        phone: hpController.text.trim().isEmpty ? null : hpController.text,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.orangeDeep,
          content: Text(
            'Akun @$username berhasil dibuat. '
            'Karyawan dapat login dengan username dan kata sandi ini.',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade800,
          content: Text(
            e.message,
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Tambah karyawan baru'),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: MangkokBrandColors.cream,
                ),
              ),
              const SizedBox(height: 16),
              _inputField(
                label: 'Nama lengkap *',
                hint: 'cth. John Tan',
                controller: namaLengkapController,
                enabled: !_isLoading,
              ),
              _inputField(
                label: 'Nama pengguna *',
                hint: 'cth. johntan',
                helperText:
                    'Digunakan saat masuk (bukan email)',
                controller: usernameController,
                enabled: !_isLoading,
              ),
              _inputField(
                label: 'Alamat email *',
                hint: 'cth. johntan@example.com',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
              ),
              _inputField(
                label: 'Kata sandi awal *',
                hint: 'Min. 6 karakter',
                controller: passwordController,
                obscure: _obscurePassword,
                enabled: !_isLoading,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.75),
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              _phoneField(),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text(
                    'Peran',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Otomatis membuat akun Authentication + database',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 12),
              _roleTile(
                title: 'Pelanggan',
                description:
                    'Hanya diizinkan untuk menggunakan fitur pemesanan saja',
              ),
              _roleTile(
                title: 'Koki',
                description:
                    'Hanya diizinkan untuk melihat menu pesanan pelanggan',
              ),
              _roleTile(
                title: 'Kasir',
                description:
                    'Mengelola pesanan, karyawan, menu, dan catatan keuangan',
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: MangkokBrandColors.surface,
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: SizedBox(
          height: 52,
          child: MangkokGradientButton(
            label: _isLoading ? 'Menyimpan...' : 'Simpan',
            onPressed: _isLoading ? null : _simpanKaryawan,
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? helperText,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    bool enabled = true,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
            cursorColor: MangkokBrandColors.orange,
            decoration: MangkokUi.textFieldDecoration(
              hintText: hint,
            ).copyWith(helperText: helperText, suffixIcon: suffix),
          ),
        ],
      ),
    );
  }

  Widget _phoneField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nomor HP',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: MangkokBrandColors.cream.withValues(alpha: 0.22),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  color: MangkokBrandColors.black.withValues(alpha: 0.35),
                ),
                child: const Text(
                  '+62',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: hpController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                  ),
                  cursorColor: MangkokBrandColors.orange,
                  decoration: MangkokUi.textFieldDecoration(
                    hintText: 'Cth. 8131234567',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roleTile({
    required String title,
    required String description,
  }) {
    return RadioListTile<String>(
      value: title,
      groupValue: selectedRole,
      onChanged: _isLoading
          ? null
          : (value) {
              setState(() => selectedRole = value!);
            },
      activeColor: MangkokBrandColors.orange,
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          color: MangkokBrandColors.cream,
        ),
      ),
      subtitle: Text(
        description,
        style: TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream.withValues(alpha: 0.55),
          fontSize: 13,
        ),
      ),
    );
  }
}
