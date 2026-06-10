import '../models/firestore_order.dart';
import '../services/order_service.dart';

/// Kebijakan notifikasi status pesanan untuk pelanggan (Firestore `orders`).
abstract final class CustomerOrderNotificationUtils {
  static const siapDiambil = 'Siap Diambil';
  static const siapDisajikan = 'Siap Disajikan';
  static const akanDatang = 'Pesanan Akan Datang';
  static const selesai = 'Selesai';

  /// Status yang memicu popup + bunyi in-app untuk pelanggan.
  static const notifyStatuses = {
    OrderService.statusSiap,
    OrderService.statusAkanDatang,
    OrderService.statusSelesai,
  };

  static bool shouldNotify(FirestoreOrder order) =>
      notificationTitle(order) != null;

  static String? notificationTitle(FirestoreOrder order) =>
      notificationTitleFor(status: order.status, orderType: order.orderType);

  static String? notificationTitleFor({
    required String status,
    required String orderType,
  }) {
    switch (status) {
      case OrderService.statusSiap:
        return orderType == 'reservasi' ? siapDisajikan : siapDiambil;
      case OrderService.statusAkanDatang:
        return akanDatang;
      case OrderService.statusSelesai:
        return selesai;
      default:
        return null;
    }
  }

  static String dedupKey(String orderId, String status) => '$orderId:$status';
}
