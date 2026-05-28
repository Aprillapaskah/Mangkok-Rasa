import 'package:flutter/material.dart';

import '../cart_controller.dart';
import '../calorie_exceed_warning_page.dart';
import '../services/order_checkout_context.dart';
import '../transaksi_page.dart';
import '../utils/calorie_menu_utils.dart';
import 'cart_guard.dart';

/// Navigasi keranjang → transaksi atau peringatan kalori berlebih.
abstract final class CalorieCheckoutNavigation {
  static void openFromCart(BuildContext context, String orderType) {
    guardCartAction(context, () {
      final checkout = OrderCheckoutContext.instance;
      final daily = checkout.calorieTargetDaily;

      if (daily != null &&
          CalorieMenuUtils.cartExceedsPerMeal(
            CartController.instance.items,
            daily,
          )) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CalorieExceedWarningPage(orderType: orderType),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TransaksiPage(orderType: orderType),
        ),
      );
    });
  }
}
