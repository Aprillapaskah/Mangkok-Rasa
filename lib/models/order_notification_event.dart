import 'firestore_order.dart';
import '../utils/customer_order_notification_utils.dart';

enum OrderNotificationKind { newOrder, statusChanged }

enum NotificationAudience { chef, kasir, customer }

/// Event notifikasi dari perubahan koleksi `orders`.
class OrderNotificationEvent {
  final OrderNotificationKind kind;
  final FirestoreOrder order;
  final String? previousStatus;

  const OrderNotificationEvent({
    required this.kind,
    required this.order,
    this.previousStatus,
  });

  bool matches(NotificationAudience audience) {
    switch (audience) {
      case NotificationAudience.chef:
        return kind == OrderNotificationKind.newOrder ||
            kind == OrderNotificationKind.statusChanged;
      case NotificationAudience.kasir:
        // Pesanan baru langsung berstatus "Disiapkan" — bukan statusChanged.
        return kind == OrderNotificationKind.newOrder ||
            kind == OrderNotificationKind.statusChanged;
      case NotificationAudience.customer:
        return kind == OrderNotificationKind.statusChanged &&
            CustomerOrderNotificationUtils.shouldNotify(order);
    }
  }
}
