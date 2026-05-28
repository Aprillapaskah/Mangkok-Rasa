import 'package:flutter/material.dart';

import 'cart_controller.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'services/order_checkout_context.dart';
import 'transaksi_page.dart';
import 'utils/calorie_menu_utils.dart';

/// Peringatan sebelum transaksi jika total kalori keranjang melebihi target per waktu makan.
class CalorieExceedWarningPage extends StatelessWidget {
  const CalorieExceedWarningPage({
    super.key,
    required this.orderType,
  });

  final String orderType;

  @override
  Widget build(BuildContext context) {
    final daily = OrderCheckoutContext.instance.calorieTargetDaily ?? 0;
    final perMeal = CalorieMenuUtils.perMealKalori(daily);
    final cartKalori = CartController.instance.totalKalori;
    final over = cartKalori - perMeal.ceil();

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Perhatian kalori'),
      body: MangkokUi.bodyGradient(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MangkokBrandColors.orangeDeep
                                .withValues(alpha: 0.35),
                            border: Border.all(
                              color: MangkokBrandColors.orange
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Icon(
                            Icons.health_and_safety_rounded,
                            size: 38,
                            color: MangkokBrandColors.yellow,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Pesanan melebihi kalori',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Total kalori pesanan Anda ($cartKalori kkal) '
                          'melebihi target per waktu makan '
                          '(${perMeal.toStringAsFixed(0)} kkal). '
                          'Lebih ${over > 0 ? over : 0} kkal dari batas yang disarankan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            height: 1.5,
                            color: MangkokBrandColors.cream.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _StatCard(
                          icon: Icons.shopping_cart_rounded,
                          label: 'Kalori pesanan',
                          value: '$cartKalori kkal',
                          accent: MangkokBrandColors.orange,
                        ),
                        const SizedBox(height: 10),
                        _StatCard(
                          icon: Icons.flag_rounded,
                          label: 'Target per waktu makan',
                          value: '${perMeal.toStringAsFixed(0)} kkal',
                          accent: MangkokBrandColors.greenHerb,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: MangkokBrandColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: MangkokBrandColors.yellow
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.tips_and_updates_outlined,
                                    size: 20,
                                    color: MangkokBrandColors.yellow
                                        .withValues(alpha: 0.9),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Jaga pola makan',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      color: MangkokBrandColors.cream
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Pertimbangkan mengurangi porsi, memilih menu '
                                'lebih ringan, atau membagi makan ke waktu lain. '
                                'Kesehatan jangka panjang lebih penting daripada '
                                'sekali makan berlebih.',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  height: 1.45,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MangkokBrandColors.cream,
                      side: BorderSide(
                        color: MangkokBrandColors.cream.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Kembali ke menu',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: MangkokGradientButton(
                    label: 'Lanjutkan pesanan',
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TransaksiPage(orderType: orderType),
                        ),
                      );
                    },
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: MangkokBrandColors.cream.withValues(alpha: 0.7),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
