import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/order_notification_event.dart';
import '../services/customer_profile_service.dart';
import '../services/customer_push_notification_service.dart';
import '../services/order_notification_hub.dart';
import '../utils/customer_order_ownership_utils.dart';
import 'order_notification_listener.dart';

/// Popup + bunyi status pesanan pelanggan (realtime dari Firestore `orders`).
class CustomerOrderNotificationScope extends StatefulWidget {
  const CustomerOrderNotificationScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<CustomerOrderNotificationScope> createState() =>
      _CustomerOrderNotificationScopeState();
}

class _CustomerOrderNotificationScopeState
    extends State<CustomerOrderNotificationScope> {
  CustomerProfile? _profile;

  @override
  void initState() {
    super.initState();
    if (FirebaseAuth.instance.currentUser != null) {
      CustomerPushNotificationService.instance.activateForCustomer();
    }
    OrderNotificationHub.instance.ensureListening();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await CustomerProfileService.fetchProfile();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  bool _isMyOrder(OrderNotificationEvent event) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return CustomerOrderOwnershipUtils.belongsToProfile(
      event.order,
      user,
      _profile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return widget.child;

    return OrderNotificationListener(
      audience: NotificationAudience.customer,
      eventFilter: _isMyOrder,
      child: widget.child,
    );
  }
}
