import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login.dart';
import 'mangkok_brand_colors.dart';
import 'register.dart';

/// Meminta login jika belum masuk. Mengembalikan `true` jika sudah/baru login.
Future<bool> requireCustomerLogin(BuildContext context) async {
  if (FirebaseAuth.instance.currentUser != null) return true;

  final action = await showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => const _LoginRequiredDialog(),
  );

  if (!context.mounted) return false;

  if (action == 'login') {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginAsPage()),
    );
  } else if (action == 'register') {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
  }

  return FirebaseAuth.instance.currentUser != null;
}

class _LoginRequiredDialog extends StatelessWidget {
  const _LoginRequiredDialog();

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
              boxShadow: [
                BoxShadow(
                  color: MangkokBrandColors.orange.withValues(alpha: 0.15),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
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
                    Icons.lock_outline_rounded,
                    color: MangkokBrandColors.orange,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Masuk dulu, ya',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: MangkokBrandColors.cream,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Login atau daftar akun pelanggan untuk menambah menu ke keranjang dan memesan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    height: 1.45,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, 'login'),
                    style: FilledButton.styleFrom(
                      backgroundColor: MangkokBrandColors.orange,
                      foregroundColor: MangkokBrandColors.cream,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Masuk',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, 'register'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MangkokBrandColors.cream,
                      side: BorderSide(
                        color: MangkokBrandColors.cream.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Daftar akun baru',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Nanti saja',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: MangkokBrandColors.cream.withValues(alpha: 0.5),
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
