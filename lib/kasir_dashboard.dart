// ignore_for_file: file_names

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'customer_page.dart';
import 'kasir_menu_page.dart';
import 'kasir_pesanan_page.dart';
import 'kasir_karyawan_page.dart';
import 'kasir_keuangan_page.dart';
import 'login.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/order_notification_event.dart';
import 'services/order_notification_hub.dart';
import 'widgets/notification_bell_button.dart';
import 'widgets/order_notification_listener.dart';
import 'widgets/store_open_toggle.dart';

class KasirDashboardPage extends StatelessWidget {
  const KasirDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CashierPage();
  }
}

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginAsPage()),
      (_) => false,
    );
  }

  void _openPesanan() {
    OrderNotificationHub.instance.clearKasirBadge();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KasirPesananPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.kasir,
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: AppBar(
        backgroundColor: MangkokBrandColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: MangkokBrandColors.cream,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: MangkokBrandColors.cream,
          tooltip: 'Kembali ke menu utama',
          onPressed: _logout,
        ),
        title: const Text(
          'Dasbor kasir',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          HubNotificationBadge(
            countSelector: (hub) => hub.kasirBadgeCount,
            onClear: _openPesanan,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: MangkokBrandColors.orange.withValues(alpha: 0.15),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              MangkokBrandColors.surface.withValues(alpha: 0.9),
              MangkokBrandColors.black,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StoreOpenToggle(),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  children: [
                    MangkokActionCard(
                icon: Icons.restaurant_menu_rounded,
                title: 'Kelola menu',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KasirMenuPage(),
                    ),
                  );
                },
              ),
              MangkokActionCard(
                icon: Icons.receipt_long_rounded,
                title: 'Pesanan',
                onTap: _openPesanan,
              ),
              MangkokActionCard(
                icon: Icons.people_alt_rounded,
                title: 'Karyawan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KasirKaryawanPage(),
                    ),
                  );
                },
              ),
              MangkokActionCard(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Keuangan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KasirKeuanganPage(),
                    ),
                  );
                },
              ),
              MangkokActionCard(
                icon: Icons.add_shopping_cart_rounded,
                title: 'Buat pesanan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerHomePage(
                        isKasirOrder: true,
                      ),
                    ),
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
  }
}
