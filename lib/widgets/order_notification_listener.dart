import 'dart:async';

import 'package:flutter/material.dart';

import '../models/order_notification_event.dart';
import '../services/order_notification_hub.dart';
import '../services/order_notification_sound_service.dart';
import '../services/push_messaging_service.dart';
import '../utils/customer_order_notification_utils.dart';
import '../utils/order_notification_dedup.dart';
import 'futuristic_order_toast.dart';

/// Menampilkan popup + bunyi saat hub mendeteksi event baru untuk [audience].
class OrderNotificationListener extends StatefulWidget {
  const OrderNotificationListener({
    super.key,
    required this.audience,
    required this.child,
    this.eventFilter,
  });

  final NotificationAudience audience;
  final Widget child;
  final bool Function(OrderNotificationEvent event)? eventFilter;

  @override
  State<OrderNotificationListener> createState() =>
      _OrderNotificationListenerState();
}

class _OrderNotificationListenerState extends State<OrderNotificationListener> {
  StreamSubscription<OrderNotificationEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
    _eventSub = OrderNotificationHub.instance.events.listen(_onEvent);
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  void _onEvent(OrderNotificationEvent event) {
    if (!mounted) return;
    if (!event.matches(widget.audience)) return;
    if (widget.eventFilter != null && widget.eventFilter!(event) == false) {
      return;
    }
    if (!OrderNotificationDedup.shouldDeliver(widget.audience, event)) {
      return;
    }

    if (widget.audience == NotificationAudience.customer &&
        event.kind == OrderNotificationKind.statusChanged &&
        CustomerOrderNotificationUtils.shouldNotify(event.order)) {
      PushMessagingService.instance.markStatusHandled(
        event.order.id,
        event.order.status,
      );
    }

    unawaited(OrderNotificationSoundService.play());

    final isStaff = widget.audience == NotificationAudience.chef ||
        widget.audience == NotificationAudience.kasir;

    FuturisticOrderToast.show(
      context,
      event: event,
      audience: widget.audience,
      persistent: isStaff,
      onTap: widget.audience == NotificationAudience.customer
          ? () => PushMessagingService.instance.openOrderDetail(
                event.order.id,
              )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
