import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../services/order_notification_hub.dart';

/// Ikon lonceng + badge neon di pojok kanan AppBar.
class HubNotificationBadge extends StatelessWidget {
  const HubNotificationBadge({
    super.key,
    required this.countSelector,
    required this.onClear,
  });

  final int Function(OrderNotificationHub hub) countSelector;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hub = OrderNotificationHub.instance;

    return ListenableBuilder(
      listenable: hub,
      builder: (context, _) {
        return NotificationBadgeAction(
          badgeCount: countSelector(hub),
          onTap: onClear,
        );
      },
    );
  }
}

class NotificationBadgeAction extends StatelessWidget {
  const NotificationBadgeAction({
    super.key,
    required this.badgeCount,
    this.onTap,
  });

  final int badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            color: MangkokBrandColors.cream,
            tooltip: 'Notifikasi pesanan',
            onPressed: onTap,
          ),
          if (badgeCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: MangkokBrandColors.cream.withValues(alpha: 0.9),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: MangkokBrandColors.cream,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
