import '../models/firestore_order.dart';
import '../models/reservation_table_config.dart';

/// Reservasi meja penuh untuk slot waktu tertentu.
class ReservationCapacityException implements Exception {
  ReservationCapacityException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Ketersediaan satu kategori meja pada slot waktu.
class ReservationSlotAvailability {
  const ReservationSlotAvailability({
    required this.table,
    required this.booked,
  });

  final ReservationTableDef table;
  final int booked;

  int get capacity => table.capacity;

  int get remaining => (capacity - booked).clamp(0, capacity);

  bool get isFull => booked >= capacity;
}

/// Snapshot ketersediaan meja (dihitung dari daftar pesanan reservasi).
class ReservationCapacitySnapshot {
  const ReservationCapacitySnapshot({
    required this.orders,
    required this.computedAt,
  });

  final List<FirestoreOrder> orders;
  final DateTime computedAt;

  List<ReservationSlotAvailability> availabilityForSlot(DateTime slot) {
    return ReservationTableConfig.all
        .map(
          (table) => ReservationSlotAvailability(
            table: table,
            booked: _countFor(table.id, slot),
          ),
        )
        .toList();
  }

  bool isCategoryFull(String categoryLabel, DateTime slot) {
    final id = ReservationTableConfig.normalizeToId(categoryLabel);
    return _countFor(id, slot) >= ReservationTableConfig.capacityForId(id);
  }

  ReservationSlotAvailability? slotForLabel(String categoryLabel, DateTime slot) {
    final id = ReservationTableConfig.normalizeToId(categoryLabel);
    final def = ReservationTableConfig.defById(id);
    if (def == null) return null;
    return ReservationSlotAvailability(
      table: def,
      booked: _countFor(id, slot),
    );
  }

  /// Slot hari ini yang sudah penuh per kategori (untuk overview).
  Map<String, List<String>> fullSlotsToday() {
    final result = <String, List<String>>{};
    final now = computedAt;
    final todayStart = DateTime(now.year, now.month, now.day);
    final uniqueSlots = <String, DateTime>{};

    for (final order in orders) {
      if (!ReservationCapacityService.blocksCapacity(order, now)) continue;
      final scheduled = order.scheduledAt;
      if (scheduled == null || scheduled.isBefore(todayStart)) continue;
      uniqueSlots[_slotKey(scheduled)] = scheduled;
    }

    for (final table in ReservationTableConfig.all) {
      final fullLabels = <String>[];

      for (final scheduled in uniqueSlots.values) {
        if (_countFor(table.id, scheduled) >= table.capacity) {
          final labels = orders
              .where((o) => _sameSlot(o.scheduledAt, scheduled))
              .map((o) => o.scheduledTimeLabel)
              .whereType<String>()
              .where((l) => l.isNotEmpty)
              .toList();
          final label = labels.isNotEmpty ? labels.first : _formatTime(scheduled);
          if (!fullLabels.contains(label)) {
            fullLabels.add(label);
          }
        }
      }

      fullLabels.sort();
      if (fullLabels.isNotEmpty) {
        result[table.label] = fullLabels;
      }
    }

    return result;
  }

  int _countFor(String categoryId, DateTime slot) {
    var count = 0;
    for (final order in orders) {
      if (!ReservationCapacityService.blocksCapacity(order, computedAt)) {
        continue;
      }
      if (ReservationTableConfig.normalizeToId(order.reservationPlace) !=
          categoryId) {
        continue;
      }
      if (!_sameSlot(order.scheduledAt, slot)) continue;
      count++;
    }
    return count;
  }

  static bool _sameSlot(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day &&
        a.hour == b.hour &&
        a.minute == b.minute;
  }

  static String _slotKey(DateTime dt) =>
      '${dt.year}-${dt.month}-${dt.day}-${dt.hour}-${dt.minute}';

  static String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}

/// Menghitung & memvalidasi kapasitas meja reservasi.
abstract final class ReservationCapacityService {
  static ReservationCapacitySnapshot snapshot(
    List<FirestoreOrder> orders, [
    DateTime? now,
  ]) {
    return ReservationCapacitySnapshot(
      orders: orders,
      computedAt: now ?? DateTime.now(),
    );
  }

  /// Reservasi masih menempati meja (belum lewat 1 jam dari jadwal).
  static bool blocksCapacity(FirestoreOrder order, [DateTime? now]) {
    final reference = now ?? DateTime.now();
    if (order.orderType != 'reservasi') return false;
    if (!order.isVisibleToStaff) return false;

    final scheduled = order.scheduledAt;
    if (scheduled == null) return false;

    final expiresAt = scheduled.add(ReservationTableConfig.holdDuration);
    return reference.isBefore(expiresAt);
  }

  static void ensureAvailable({
    required List<FirestoreOrder> orders,
    required String reservationPlace,
    required DateTime scheduledAt,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final id = ReservationTableConfig.normalizeToId(reservationPlace);
    final def = ReservationTableConfig.defById(id);
    if (def == null) {
      throw ReservationCapacityException('Kategori meja tidak dikenali.');
    }

    final snap = snapshot(orders, reference);
    final slot = snap.slotForLabel(reservationPlace, scheduledAt);
    if (slot != null && slot.isFull) {
      final jam = ReservationCapacitySnapshot._formatTime(scheduledAt);
      throw ReservationCapacityException(
        '${def.label} penuh untuk jam $jam. Pilih kategori atau jam lain.',
      );
    }
  }
}
