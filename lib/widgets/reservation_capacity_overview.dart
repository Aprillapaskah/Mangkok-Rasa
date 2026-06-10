import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../models/reservation_table_config.dart';
import '../services/reservation_capacity_service.dart';
import '../models/firestore_order.dart';

/// Ringkasan ketersediaan meja reservasi (realtime dari pesanan Firestore).
class ReservationCapacityOverview extends StatelessWidget {
  const ReservationCapacityOverview({
    super.key,
    required this.orders,
    this.focusedSlot,
  });

  final List<FirestoreOrder> orders;
  final DateTime? focusedSlot;

  @override
  Widget build(BuildContext context) {
    final snap = ReservationCapacityService.snapshot(orders);

    if (focusedSlot != null) {
      return _FocusedSlotCard(
        availability: snap.availabilityForSlot(focusedSlot!),
        slotLabel: _formatSlot(focusedSlot!),
      );
    }

    final fullToday = snap.fullSlotsToday();
    if (fullToday.isEmpty) {
      return _banner(
        icon: Icons.event_available_rounded,
        color: MangkokBrandColors.greenHerb,
        title: 'Semua kategori meja masih tersedia hari ini',
        subtitle: 'Kapasitas: Kursi 8 · Lesehan Atas 10 · Lesehan Bawah 10',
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
                  Icons.table_restaurant_rounded,
                  size: 18,
                  color: MangkokBrandColors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kapasitas meja hari ini',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...ReservationTableConfig.all.map((table) {
              final fullSlots = fullToday[table.label] ?? const <String>[];
              final isAnyFull = fullSlots.isNotEmpty;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      table.icon,
                      size: 16,
                      color: isAnyFull
                          ? MangkokBrandColors.orange
                          : MangkokBrandColors.greenHerb,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${table.label} (maks. ${table.capacity} meja)',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: MangkokBrandColors.cream,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAnyFull
                                ? 'Penuh: ${fullSlots.join(', ')}'
                                : 'Masih tersedia',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              height: 1.3,
                              color: isAnyFull
                                  ? MangkokBrandColors.orange
                                  : MangkokBrandColors.greenHerb,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _banner({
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

  static String _formatSlot(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}

class _FocusedSlotCard extends StatelessWidget {
  const _FocusedSlotCard({
    required this.availability,
    required this.slotLabel,
  });

  final List<ReservationSlotAvailability> availability;
  final String slotLabel;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ketersediaan jam $slotLabel',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: MangkokBrandColors.cream,
              ),
            ),
            const SizedBox(height: 10),
            ...availability.map((slot) {
              final full = slot.isFull;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        slot.table.label,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: MangkokBrandColors.cream.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (full
                                ? MangkokBrandColors.orange
                                : MangkokBrandColors.greenHerb)
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: (full
                                  ? MangkokBrandColors.orange
                                  : MangkokBrandColors.greenHerb)
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        full
                            ? 'Penuh'
                            : '${slot.remaining}/${slot.capacity} tersisa',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: full
                              ? MangkokBrandColors.orange
                              : MangkokBrandColors.greenHerb,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
