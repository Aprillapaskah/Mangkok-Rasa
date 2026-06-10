import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/firestore_order.dart';
import '../models/order_notification_event.dart';
import 'order_service.dart';

/// Pantau perubahan pesanan Firestore — badge & popup in-app.
///
/// Menggunakan [OrderService.streamOrders] (realtime snapshot).
/// Event dibroadcast ke semua [OrderNotificationListener] yang relevan.
class OrderNotificationHub extends ChangeNotifier {
  OrderNotificationHub._();

  static final OrderNotificationHub instance = OrderNotificationHub._();

  StreamSubscription<List<FirestoreOrder>>? _subscription;
  final Map<String, String> _lastStatus = {};
  final Set<String> _knownIds = {};
  bool _ready = false;

  final _eventController =
      StreamController<OrderNotificationEvent>.broadcast();

  /// Aliran event realtime — setiap listener memfilter audience sendiri.
  Stream<OrderNotificationEvent> get events => _eventController.stream;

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
        _publish(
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
        _publish(
          OrderNotificationEvent(
            kind: OrderNotificationKind.statusChanged,
            order: order,
            previousStatus: prev,
          ),
        );
        kasirBadgeCount++;
        chefBadgeCount++;
      }
    }

    notifyListeners();
  }

  void _publish(OrderNotificationEvent event) {
    if (_eventController.isClosed) return;
    _eventController.add(event);
    notifyListeners();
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
    _eventController.close();
    super.dispose();
  }
}
