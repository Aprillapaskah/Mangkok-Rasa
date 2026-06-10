import 'package:flutter/material.dart';
import 'cart_controller.dart';
import 'customer_pesanan_page.dart';
import 'services/order_checkout_context.dart';
import 'price_format.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class InvoicePage extends StatelessWidget {
  final String paymentMethod;
  final int total;

  const InvoicePage({
    super.key,
    required this.paymentMethod,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Bukti pembayaran'),
      body: MangkokUi.bodyGradient(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: MangkokBrandColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: MangkokBrandColors.orange.withValues(alpha: 0.28),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Struk pembayaran',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: MangkokBrandColors.cream,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Cara bayar: $paymentMethod',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream.withValues(alpha: 0.75),
                      ),
                    ),
                    Text(
                      'Tanggal: ${DateTime.now()}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MangkokBrandColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.18),
                    ),
                  ),
                  child: ListView(
                    children: cart.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.menu.title} x${item.qty}',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: MangkokBrandColors.cream,
                                ),
                              ),
                            ),
                            Text(
                              PriceFormat.rupiah(item.totalPrice),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: MangkokBrandColors.yellow,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Text(
                      'JUMLAH',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      PriceFormat.rupiah(total),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.yellow,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: MangkokGradientButton(
                  label: 'Selesai',
                  onPressed: () {
                    final isKasir =
                        OrderCheckoutContext.instance.isKasirOrder;
                    cart.clearCart();
                    OrderCheckoutContext.instance.clear();

                    if (isKasir) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                      return;
                    }

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerPesananPage(),
                      ),
                      (route) => route.isFirst,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
