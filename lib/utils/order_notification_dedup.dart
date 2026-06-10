import '../models/order_notification_event.dart';
import '../utils/customer_order_notification_utils.dart';

/// Cegah popup/bunyi ganda untuk event yang sama (beberapa listener aktif).
abstract final class OrderNotificationDedup {
  static final _keys = <String>{};

  static bool shouldDeliver(
    NotificationAudience audience,
    OrderNotificationEvent event,
  ) {
    final key = switch (event.kind) {
      OrderNotificationKind.newOrder => '$audience:n:${event.order.id}',
      OrderNotificationKind.statusChanged =>
        '$audience:s:${CustomerOrderNotificationUtils.dedupKey(event.order.id, event.order.status)}',
    };

    if (_keys.contains(key)) return false;
    _keys.add(key);

    Future<void>.delayed(const Duration(seconds: 4), () {
      _keys.remove(key);
    });

    return true;
  }
}
