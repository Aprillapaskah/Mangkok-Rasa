import 'package:flutter/material.dart';
import 'cart_controller.dart';
import 'navigation/calorie_checkout_navigation.dart';
import 'price_format.dart';
import 'mangkok_brand_colors.dart';

class FloatingCartBar extends StatelessWidget {
  final String orderType;

  const FloatingCartBar({
    super.key,
    required this.orderType,
  });

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: cart,
        builder: (context, _) {
          if (cart.totalItem == 0) {
            return const SizedBox();
          }

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () =>
                  CalorieCheckoutNavigation.openFromCart(context, orderType),
              child: Ink(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
                  ),
                  border: Border.all(
                    color: MangkokBrandColors.cream.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: MangkokBrandColors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        cart.totalItem.toString(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          color: MangkokBrandColors.cream,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        orderType == 'reservasi'
                            ? 'Lanjut reservasi'
                            : 'Lihat keranjang',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: MangkokBrandColors.cream,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    Text(
                      PriceFormat.rupiah(cart.totalPrice),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.yellow,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
