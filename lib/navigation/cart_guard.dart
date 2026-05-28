import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth_prompt.dart';
import '../mangkok_brand_colors.dart';
import '../store_status_scope.dart';

/// Jalankan aksi keranjang; tamu diminta login terlebih dahulu.
Future<void> guardCartAction(
  BuildContext context,
  VoidCallback action,
) async {
  final isOpen = StoreStatusScope.isOpenOf(context);
  if (!isOpen) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Restoran tutup. Pemesanan tidak tersedia.',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        backgroundColor: MangkokBrandColors.orangeDeep,
      ),
    );
    return;
  }

  if (FirebaseAuth.instance.currentUser != null) {
    action();
    return;
  }
  if (await requireCustomerLogin(context)) {
    if (!context.mounted) return;
    if (!StoreStatusScope.isOpenOf(context)) return;
    action();
  }
}
