import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'price_format.dart';
import 'services/order_service.dart';
import 'widgets/order_card.dart';

/// Detail pesanan pelanggan — dibuka dari notifikasi status.
class CustomerOrderDetailPage extends StatelessWidget {
  const CustomerOrderDetailPage({
    super.key,
    required this.orderId,
  });

  final String orderId;

  bool _belongsToCurrentUser(FirestoreOrder order) {
    final email = FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) return false;
    return order.customerEmail.trim().toLowerCase() == email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Detail pesanan'),
      body: MangkokUi.bodyGradient(
        child: StreamBuilder<FirestoreOrder?>(
          stream: OrderService.streamOrder(orderId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _message(
                icon: Icons.error_outline_rounded,
                text: 'Gagal memuat pesanan.',
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: MangkokBrandColors.orange,
                ),
              );
            }

            final order = snapshot.data;
            if (order == null) {
              return _message(
                icon: Icons.search_off_rounded,
                text: 'Pesanan tidak ditemukan.',
              );
            }

            if (!_belongsToCurrentUser(order)) {
              return _message(
                icon: Icons.lock_outline_rounded,
                text: 'Pesanan ini bukan milik akun Anda.',
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _HeaderCard(order: order),
                const SizedBox(height: 14),
                OrderCard(
                  order: order,
                  showCustomer: false,
                  showPaymentProof: order.hasPaymentProof,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _message({required IconData icon, required String text}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: MangkokBrandColors.cream.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: MangkokBrandColors.cream.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.order});

  final FirestoreOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MangkokBrandColors.orangeDeep.withValues(alpha: 0.45),
            MangkokBrandColors.card.withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.orderNumberLabel,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: MangkokBrandColors.cream,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${order.orderTypeLabel} · Jam ${order.timeLabel}',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: MangkokBrandColors.cream.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            PriceFormat.rupiah(order.totalPrice),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MangkokBrandColors.yellow,
            ),
          ),
        ],
      ),
    );
  }
}
