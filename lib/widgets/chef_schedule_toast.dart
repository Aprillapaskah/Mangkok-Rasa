import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../models/firestore_order.dart';
import '../services/order_notification_sound_service.dart';
import '../utils/order_schedule_utils.dart';

/// Popup peringatan jadwal untuk halaman dapur.
abstract final class ChefScheduleToast {
  static void show(BuildContext context, FirestoreOrder order) {
    unawaited(OrderNotificationSoundService.play());

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _ScheduleToastCard(
        message: OrderScheduleUtils.urgencyMessage(order),
        onDismiss: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 5), () {
      if (entry.mounted) entry.remove();
    });
  }
}

class _ScheduleToastCard extends StatefulWidget {
  const _ScheduleToastCard({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  State<_ScheduleToastCard> createState() => _ScheduleToastCardState();
}

class _ScheduleToastCardState extends State<_ScheduleToastCard>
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
    _slide = Tween(begin: const Offset(0, -1.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 72,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.shade900.withValues(alpha: 0.85),
                      MangkokBrandColors.card.withValues(alpha: 0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: MangkokBrandColors.orange.withValues(alpha: 0.7),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.35),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: MangkokBrandColors.yellow,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: MangkokBrandColors.cream,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: MangkokBrandColors.cream.withValues(alpha: 0.7),
                      onPressed: widget.onDismiss,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
