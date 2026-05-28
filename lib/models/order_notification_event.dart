import 'firestore_order.dart';

enum OrderNotificationKind { newOrder, statusChanged }

enum NotificationAudience { chef, kasir }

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
        return kind == OrderNotificationKind.newOrder;
      case NotificationAudience.kasir:
        return kind == OrderNotificationKind.statusChanged;
    }
  }
}
