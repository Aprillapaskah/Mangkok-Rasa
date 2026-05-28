// ignore_for_file: strict_top_level_inference, use_build_context_synchronously

import 'package:flutter/material.dart';

import 'pickup_order_page.dart';
import 'cart_controller.dart';
import 'price_format.dart';
import 'reserve_page.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class TransaksiPage extends StatefulWidget {
  final String orderType;
  final String? customerName;
  final String? pickupTime;

  const TransaksiPage({
    super.key,
    required this.orderType,
    this.customerName,
    this.pickupTime,
  });

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  final cart = CartController.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Transaksi'),
      body: MangkokUi.bodyGradient(
        child: AnimatedBuilder(
          animation: cart,
          builder: (context, _) {
            final int total = cart.totalPrice;

            if (cart.items.isEmpty) {
              return Center(
                child: Text(
                  'Keranjang kosong',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                  ),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return _buildItemCard(item);
                    },
                  ),
                ),
                _buildPaymentSection(total),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildItemCard(item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: MangkokBrandColors.orange.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item.menu.image,
              width: 65,
              height: 65,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 65,
                height: 65,
                color: MangkokBrandColors.surface,
                child: Icon(
                  Icons.fastfood_rounded,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.menu.title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: MangkokBrandColors.cream,
                  ),
                ),
                if (item.varian.isNotEmpty)
                  Text(
                    item.varian.join(', '),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  PriceFormat.rupiah(item.totalPrice),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.yellow,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _buildQtyControl(item),
        ],
      ),
    );
  }

  Widget _buildQtyControl(item) {
    return Row(
      children: [
        _circleBtn(Icons.remove_rounded, () {
          if (item.qty > 1) {
            cart.removeItem(item.menu.id);
            cart.addItem(
              item.menu,
              item.qty - 1,
              item.varian,
              item.varianHarga,
            );
          } else {
            cart.removeItem(item.menu.id);
          }
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            '${item.qty}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
        _circleBtn(Icons.add_rounded, () {
          cart.addItem(
            item.menu,
            1,
            item.varian,
            item.varianHarga,
          );
        }),
      ],
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                MangkokBrandColors.orange.withValues(alpha: 0.95),
                MangkokBrandColors.orangeDeep,
              ],
            ),
          ),
          child: Icon(icon, size: 16, color: MangkokBrandColors.cream),
        ),
      ),
    );
  }

  Widget _buildPaymentSection(int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      decoration: BoxDecoration(
        color: MangkokBrandColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: MangkokBrandColors.orange.withValues(alpha: 0.25),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: MangkokBrandColors.orange.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Ringkasan pembayaran',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: MangkokBrandColors.cream.withValues(alpha: 0.9),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...cart.items.map((item) {
            return _row(
              '${item.menu.title} x${item.qty}',
              item.totalPrice,
            );
          }),
          Divider(color: MangkokBrandColors.cream.withValues(alpha: 0.12)),
          _row('Jumlah total', total, isBold: true),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: MangkokGradientButton(
              label: widget.orderType == 'reservasi'
                  ? 'Lanjut reservasi'
                  : 'Lanjut ambil di tempat',
              onPressed: () {
                if (widget.orderType == 'reservasi') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReservePage(),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PickupOrderPage(),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String title, int value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream.withValues(alpha: 0.85),
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            PriceFormat.rupiah(value),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold
                  ? MangkokBrandColors.yellow
                  : MangkokBrandColors.cream,
            ),
          ),
        ],
      ),
    );
  }
}
