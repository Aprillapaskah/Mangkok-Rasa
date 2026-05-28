import 'package:flutter/material.dart';

import '../models/order_notification_event.dart';
import '../services/order_notification_hub.dart';
import 'futuristic_order_toast.dart';

/// Menampilkan popup saat hub mendeteksi event baru untuk [audience].
class OrderNotificationListener extends StatefulWidget {
  const OrderNotificationListener({
    super.key,
    required this.audience,
    required this.child,
  });

  final NotificationAudience audience;
  final Widget child;

  @override
  State<OrderNotificationListener> createState() =>
      _OrderNotificationListenerState();
}

class _OrderNotificationListenerState extends State<OrderNotificationListener> {
  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
    OrderNotificationHub.instance.addListener(_onHubChanged);
  }

  @override
  void dispose() {
    OrderNotificationHub.instance.removeListener(_onHubChanged);
    super.dispose();
  }

  void _onHubChanged() {
    if (!mounted) return;

    final events =
        OrderNotificationHub.instance.consumeFor(widget.audience);

    for (final event in events) {
      FuturisticOrderToast.show(context, event: event);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
