import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/firestore_order.dart';
import '../models/order_notification_event.dart';
import 'order_service.dart';

/// Pantau perubahan pesanan Firestore — badge & popup in-app.
class OrderNotificationHub extends ChangeNotifier {
  OrderNotificationHub._();

  static final OrderNotificationHub instance = OrderNotificationHub._();

  StreamSubscription<List<FirestoreOrder>>? _subscription;
  final Map<String, String> _lastStatus = {};
  final Set<String> _knownIds = {};
  bool _ready = false;

  final List<OrderNotificationEvent> _pending = [];

  int chefBadgeCount = 0;
  int kasirBadgeCount = 0;

  void ensureListening() {
    _subscription ??= OrderService.streamOrders().listen(
      _onOrders,
      onError: (e) => debugPrint('OrderNotificationHub: $e'),
    );
  }

  void _onOrders(List<FirestoreOrder> orders) {
    if (!_ready) {
      for (final o in orders) {
        _knownIds.add(o.id);
        _lastStatus[o.id] = o.status;
      }
      _ready = true;
      notifyListeners();
      return;
    }

    for (final order in orders) {
      if (!_knownIds.contains(order.id)) {
        _knownIds.add(order.id);
        _lastStatus[order.id] = order.status;
        _enqueue(
          OrderNotificationEvent(
            kind: OrderNotificationKind.newOrder,
            order: order,
          ),
        );
        chefBadgeCount++;
        kasirBadgeCount++;
        continue;
      }

      final prev = _lastStatus[order.id];
      if (prev != null && prev != order.status) {
        _lastStatus[order.id] = order.status;
        _enqueue(
          OrderNotificationEvent(
            kind: OrderNotificationKind.statusChanged,
            order: order,
            previousStatus: prev,
          ),
        );
        kasirBadgeCount++;
      }
    }

    notifyListeners();
  }

  void _enqueue(OrderNotificationEvent event) {
    _pending.add(event);
  }

  /// Ambil event untuk audience lalu hapus dari antrian.
  List<OrderNotificationEvent> consumeFor(NotificationAudience audience) {
    final taken = <OrderNotificationEvent>[];
    _pending.removeWhere((e) {
      if (e.matches(audience)) {
        taken.add(e);
        return true;
      }
      return false;
    });
    return taken;
  }

  void clearChefBadge() {
    chefBadgeCount = 0;
    notifyListeners();
  }

  void clearKasirBadge() {
    kasirBadgeCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
