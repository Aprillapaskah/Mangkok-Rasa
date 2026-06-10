import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../models/order_notification_event.dart';
import '../utils/customer_order_notification_utils.dart';
import '../widgets/order_status_filter_bar.dart';

/// Popup notifikasi futuristik (glass + neon) di atas layar.
abstract final class FuturisticOrderToast {
  static const _stackGap = 118.0;
  static final List<OverlayEntry> _persistentEntries = [];

  static void show(
    BuildContext context, {
    required OrderNotificationEvent event,
    NotificationAudience? audience,
    VoidCallback? onTap,
    bool persistent = false,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final accent = OrderStatusFilterBar.accentFor(event.order.status);
    final icon = OrderStatusFilterBar.iconFor(event.order.status);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        final stackIndex = persistent
            ? _persistentEntries.indexOf(entry).clamp(0, 999)
            : 0;
        return _ToastCard(
          event: event,
          audience: audience,
          accent: accent,
          icon: icon,
          stackIndex: stackIndex,
          persistent: persistent,
          onDismiss: () => _dismiss(entry, persistent: persistent),
          onTap: onTap,
        );
      },
    );

    overlay.insert(entry);

    if (persistent) {
      _persistentEntries.add(entry);
      return;
    }

    final duration =
        event.kind == OrderNotificationKind.newOrder ||
                (audience == NotificationAudience.customer &&
                    event.kind == OrderNotificationKind.statusChanged)
            ? const Duration(seconds: 5)
            : const Duration(seconds: 4);
    Future.delayed(duration, () {
      if (entry.mounted) entry.remove();
    });
  }

  static void _dismiss(OverlayEntry entry, {required bool persistent}) {
    if (!entry.mounted) return;
    entry.remove();
    if (!persistent) return;

    _persistentEntries.remove(entry);
    for (var i = 0; i < _persistentEntries.length; i++) {
      _persistentEntries[i].markNeedsBuild();
    }
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.event,
    this.audience,
    required this.accent,
    required this.icon,
    required this.stackIndex,
    required this.persistent,
    required this.onDismiss,
    this.onTap,
  });

  final OrderNotificationEvent event;
  final NotificationAudience? audience;
  final Color accent;
  final IconData icon;
  final int stackIndex;
  final bool persistent;
  final VoidCallback onDismiss;
  final VoidCallback? onTap;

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
    if (widget.audience == NotificationAudience.customer &&
        widget.event.kind == OrderNotificationKind.statusChanged) {
      return CustomerOrderNotificationUtils.notificationTitle(
            widget.event.order,
          ) ??
          'Status pesanan diperbarui';
    }

    switch (widget.event.kind) {
      case OrderNotificationKind.newOrder:
        return 'Pesanan baru masuk';
      case OrderNotificationKind.statusChanged:
        return 'Status pesanan diperbarui';
    }
  }

  String get _subtitle {
    final order = widget.event.order;

    if (widget.audience == NotificationAudience.customer &&
        widget.event.kind == OrderNotificationKind.statusChanged) {
      return '${order.orderNumberLabel} · ${order.orderTypeLabel} · Jam ${order.timeLabel}';
    }

    if (widget.event.kind == OrderNotificationKind.statusChanged &&
        widget.event.previousStatus != null) {
      return '${widget.event.previousStatus} → ${order.status} · ${order.customerName}';
    }

    if (widget.event.kind == OrderNotificationKind.newOrder) {
      return order.customerName;
    }

    final items = order.items
        .take(2)
        .map((i) => '${i.qty}x ${i.title}')
        .join(', ');
    final suffix = order.items.length > 2 ? '…' : '';
    return items.isEmpty ? order.orderTypeLabel : '$items$suffix';
  }

  bool get _showOrderMeta =>
      widget.event.kind == OrderNotificationKind.newOrder ||
      widget.persistent ||
      (widget.audience == NotificationAudience.customer &&
          widget.event.kind == OrderNotificationKind.statusChanged);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top +
        8 +
        (widget.stackIndex * FuturisticOrderToast._stackGap);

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
                onTap: () async {
                  if (widget.onTap != null) {
                    widget.onTap!();
                  }
                  if (!widget.persistent) {
                    await _dismiss();
                  }
                },
                onVerticalDragEnd: widget.persistent
                    ? null
                    : (_) => _dismiss(),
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
                            if (_showOrderMeta) ...[
                              const SizedBox(height: 6),
                              _MetaRow(
                                icon: Icons.receipt_long_rounded,
                                label:
                                    'No. ${widget.event.order.orderNumberLabel}',
                              ),
                              const SizedBox(height: 4),
                              _MetaRow(
                                icon: Icons.schedule_rounded,
                                label: 'Jam ${widget.event.order.timeLabel}',
                              ),
                            ],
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
                        tooltip: 'Tutup',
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

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: MangkokBrandColors.cream.withValues(alpha: 0.55),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: MangkokBrandColors.cream.withValues(alpha: 0.68),
            ),
          ),
        ),
      ],
    );
  }
}
