import 'dart:io';

import '../cart_controller.dart';
import '../cloudinary_service.dart';
import 'order_checkout_context.dart';
import 'order_service.dart';

abstract final class PaymentProofService {
  static Future<String> uploadProof(File imageFile) {
    return CloudinaryService.uploadPaymentProof(imageFile);
  }

  /// Upload bukti (jika perlu), lalu simpan pesanan ke Firestore sekali.
  static Future<String> submitPaidOrder({
    required String paymentMethod,
    String? proofUrl,
  }) async {
    final draft = OrderCheckoutContext.instance.pendingCheckout;
    if (draft == null) {
      throw Exception(
        'Data pesanan tidak lengkap. Ulangi dari keranjang.',
      );
    }

    final cart = CartController.instance;
    if (cart.items.isEmpty) {
      throw Exception('Keranjang kosong.');
    }

    final orderId = await OrderService.createPaidOrderFromCart(
      orderType: draft.orderType,
      cartItems: cart.items,
      customerName: draft.customerName,
      customerEmail: draft.customerEmail,
      scheduledAt: draft.scheduledAt,
      scheduledTimeLabel: draft.scheduledTimeLabel,
      reservationSeats: draft.reservationSeats,
      reservationPlace: draft.reservationPlace,
      paymentMethod: paymentMethod,
      proofUrl: proofUrl,
    );

    OrderCheckoutContext.instance.setLastOrder(
      orderId: orderId,
      orderType: draft.orderType,
    );

    return orderId;
  }
}
