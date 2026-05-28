import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../models/order_notification_event.dart';
import '../widgets/order_status_filter_bar.dart';

/// Popup notifikasi futuristik (glass + neon) di atas layar.
abstract final class FuturisticOrderToast {
  static void show(
    BuildContext context, {
    required OrderNotificationEvent event,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final accent = OrderStatusFilterBar.accentFor(event.order.status);
    final icon = OrderStatusFilterBar.iconFor(event.order.status);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _ToastCard(
        event: event,
        accent: accent,
        icon: icon,
        onDismiss: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 4), () {
      if (entry.mounted) entry.remove();
    });
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.event,
    required this.accent,
    required this.icon,
    required this.onDismiss,
  });

  final OrderNotificationEvent event;
  final Color accent;
  final IconData icon;
  final VoidCallback onDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _slide = Tween(begin: const Offset(0, -1), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await _ctrl.reverse();
    widget.onDismiss();
  }

  String get _title {
    switch (widget.event.kind) {
      case OrderNotificationKind.newOrder:
        return 'Pesanan baru masuk';
      case OrderNotificationKind.statusChanged:
        return 'Status pesanan diperbarui';
    }
  }

  String get _subtitle {
    final order = widget.event.order;

    if (widget.event.kind == OrderNotificationKind.statusChanged &&
        widget.event.previousStatus != null) {
      return '${widget.event.previousStatus} → ${order.status}';
    }

    final items = order.items
        .take(2)
        .map((i) => '${i.qty}x ${i.title}')
        .join(', ');
    final suffix = order.items.length > 2 ? '…' : '';
    return items.isEmpty ? order.orderTypeLabel : '$items$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 8;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: GestureDetector(
                onTap: _dismiss,
                onVerticalDragEnd: (_) => _dismiss(),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        widget.accent.withValues(alpha: 0.22),
                        MangkokBrandColors.card.withValues(alpha: 0.92),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.accent.withValues(alpha: 0.65),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.accent.withValues(alpha: 0.35),
                        blurRadius: 24,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.accent.withValues(alpha: 0.25),
                          border: Border.all(
                            color: widget.accent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Icon(
                          widget.icon,
                          color: widget.accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: MangkokBrandColors.cream,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: MangkokBrandColors.cream
                                    .withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: widget.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: widget.accent.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                widget.event.order.status,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: widget.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: MangkokBrandColors.cream.withValues(alpha: 0.6),
                        ),
                        onPressed: _dismiss,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
