import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../models/pickup_slot_config.dart';
import '../models/firestore_order.dart';
import '../services/pickup_capacity_service.dart';

/// Ringkasan kapasitas slot pickup per jam (realtime).
class PickupCapacityOverview extends StatelessWidget {
  const PickupCapacityOverview({
    super.key,
    required this.orders,
    this.focusedTime,
  });

  final List<FirestoreOrder> orders;
  final TimeOfDay? focusedTime;

  @override
  Widget build(BuildContext context) {
    final snap = PickupCapacityService.snapshot(orders);

    if (focusedTime != null) {
      final slot = snap.forTimeOfDay(focusedTime!);
      return _SlotCard(slot: slot);
    }

    final fullToday = snap.fullWindowLabelsToday();
    if (fullToday.isEmpty) {
      return _infoBanner(
        icon: Icons.check_circle_outline_rounded,
        color: MangkokBrandColors.greenHerb,
        title: 'Semua slot pickup masih tersedia hari ini',
        subtitle:
            'Maks. ${PickupSlotConfig.maxOrdersPerHour} pesanan per jam '
            '(contoh: 10:00–11:00)',
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MangkokBrandColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: MangkokBrandColors.orange.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.access_time_filled_rounded,
                  size: 18,
                  color: MangkokBrandColors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Slot pickup penuh hari ini',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...fullToday.map(
              (label) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $label — Penuh',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: MangkokBrandColors.orange,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBanner({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({required this.slot});

  final PickupHourSlotAvailability slot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MangkokBrandColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: MangkokBrandColors.orange.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Slot ${slot.label}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Maks. ${PickupSlotConfig.maxOrdersPerHour} pesanan per jam',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: (slot.isFull
                        ? MangkokBrandColors.orange
                        : MangkokBrandColors.greenHerb)
                    .withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: (slot.isFull
                          ? MangkokBrandColors.orange
                          : MangkokBrandColors.greenHerb)
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                slot.isFull
                    ? 'Penuh'
                    : '${slot.remaining}/${slot.capacity} tersisa',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: slot.isFull
                      ? MangkokBrandColors.orange
                      : MangkokBrandColors.greenHerb,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
