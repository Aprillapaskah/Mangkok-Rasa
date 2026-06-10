import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'calorie_page.dart';
import 'cart_controller.dart';
import 'customer_pesanan_page.dart';
import 'login.dart';
import 'menu_page.dart';
import 'navigation/role_navigation.dart';
import 'services/order_checkout_context.dart';
import 'services/customer_push_notification_service.dart';
import 'widgets/customer_order_notification_scope.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({
    super.key,
    this.isKasirOrder = false,
  });

  /// `true` jika dibuka dari dasbor kasir (input nama pelanggan nanti).
  final bool isKasirOrder;

  Future<void> _logout(BuildContext context) async {
    await CustomerPushNotificationService.instance.deactivateForCustomer();
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginAsPage()),
      (_) => false,
    );
  }

  Future<void> _startService(
    BuildContext context,
    String orderType,
  ) async {
    CartController.instance.clearCart();

    if (isKasirOrder) {
      await OrderCheckoutContext.instance.beginKasirCheckout(orderType);
    } else {
      OrderCheckoutContext.instance.beginCheckout(orderType);
    }

    if (!context.mounted) return;

    Navigator.push(
      context,
      RoleNavigation.fadeRoute(
        MenuPage(orderType: orderType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(
        title: isKasirOrder ? 'Pesan untuk pelanggan' : 'Layanan',
        automaticallyImplyLeading: isKasirOrder,
        leading: isKasirOrder
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => Navigator.maybePop(context),
              )
            : null,
        actions: isKasirOrder
            ? null
            : [
                IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  tooltip: 'Keluar',
                  onPressed: () => _logout(context),
                ),
              ],
      ),
      body: MangkokUi.bodyGradient(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  isKasirOrder ? 'Pilih jenis pesanan' : 'Pilih layanan',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: MangkokBrandColors.cream,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isKasirOrder
                      ? 'Sama seperti pelanggan: reservasi atau ambil di tempat. '
                          'Nama pelanggan diisi pada langkah berikutnya.'
                      : 'Reservasi, ambil di tempat, atau rekomendasi menu sesuai kalori.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    height: 1.4,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.62),
                  ),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    children: [
                      MangkokActionCard(
                        icon: Icons.event_seat_rounded,
                        title: 'Reservasi',
                        onTap: () => _startService(context, 'reservasi'),
                      ),
                      MangkokActionCard(
                        icon: Icons.shopping_bag_rounded,
                        title: 'Ambil di tempat',
                        onTap: () => _startService(
                          context,
                          RoleNavigation.customerOrderType,
                        ),
                      ),
                      if (!isKasirOrder)
                        MangkokActionCard(
                          icon: Icons.receipt_long_rounded,
                          title: 'Pesanan saya',
                          onTap: () {
                            Navigator.push(
                              context,
                              RoleNavigation.fadeRoute(
                                const CustomerPesananPage(),
                              ),
                            );
                          },
                        ),
                      if (!isKasirOrder)
                        MangkokActionCard(
                          icon: Icons.local_fire_department_rounded,
                          title: 'Hitung kalori',
                          onTap: () {
                            Navigator.push(
                              context,
                              RoleNavigation.fadeRoute(const CaloriePage()),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (isKasirOrder || FirebaseAuth.instance.currentUser == null) {
      return home;
    }

    return CustomerOrderNotificationScope(child: home);
  }
}
