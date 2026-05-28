import 'package:flutter/material.dart';

import '../Kasir_dashboard.dart';
import '../chef_page.dart';
import '../customer_page.dart';
import '../login.dart';
import '../user_role.dart';

/// Navigasi beranda per role setelah login / redirect.
abstract final class RoleNavigation {
  static const customerOrderType = 'pickup';

  static Widget homeForRole(String role) {
    switch (role) {
      case UserRole.kasir:
        return const KasirDashboardPage();
      case UserRole.chef:
        return const ChefPage();
      case UserRole.customer:
        return const CustomerHomePage();
      default:
        return const LoginAsPage();
    }
  }

  static Route<T> fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 450),
    );
  }

  /// Ganti seluruh stack dengan halaman utama sesuai role.
  static void replaceWithRoleHome(BuildContext context, String role) {
    Navigator.pushAndRemoveUntil(
      context,
      fadeRoute(homeForRole(role)),
      (_) => false,
    );
  }

  /// Setelah tambah ke keranjang → kembali ke daftar menu.
  static void popAfterAddToCart(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }
}
