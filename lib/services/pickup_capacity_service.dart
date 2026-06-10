import 'package:flutter/material.dart';

import '../models/firestore_order.dart';
import '../models/pickup_slot_config.dart';
import '../utils/pickup_slot_utils.dart';

/// Slot pickup penuh untuk jam tertentu.
class PickupCapacityException implements Exception {
  PickupCapacityException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Ketersediaan satu slot pickup (per jam).
class PickupHourSlotAvailability {
  const PickupHourSlotAvailability({
    required this.windowStart,
    required this.booked,
  });

  final DateTime windowStart;
  final int booked;

  int get capacity => PickupSlotConfig.maxOrdersPerHour;

  int get remaining => (capacity - booked).clamp(0, capacity);

  bool get isFull => booked >= capacity;

  String get label => PickupSlotUtils.windowLabel(windowStart);
}

/// Snapshot kapasitas pickup dari daftar pesanan Firestore.
class PickupCapacitySnapshot {
  const PickupCapacitySnapshot({
    required this.orders,
    required this.computedAt,
  });

  final List<FirestoreOrder> orders;
  final DateTime computedAt;

  int countForWindow(DateTime windowStart) {
    var count = 0;
    for (final order in orders) {
      if (!PickupCapacityService.countsTowardCapacity(order)) continue;
      if (PickupSlotUtils.isInWindow(order.scheduledAt!, windowStart)) {
        count++;
      }
    }
    return count;
  }

  PickupHourSlotAvailability forWindow(DateTime windowStart) {
    return PickupHourSlotAvailability(
      windowStart: windowStart,
      booked: countForWindow(windowStart),
    );
  }

  PickupHourSlotAvailability forScheduled(DateTime scheduled) =>
      forWindow(PickupSlotUtils.windowStartFor(scheduled));

  PickupHourSlotAvailability forTimeOfDay(TimeOfDay time) =>
      forWindow(PickupSlotUtils.windowStartForTimeOfDay(time));

  bool isWindowFull(DateTime windowStart) =>
      countForWindow(windowStart) >= PickupSlotConfig.maxOrdersPerHour;

  /// Slot hari ini yang sudah penuh (untuk overview).
  List<String> fullWindowLabelsToday() {
    final todayStart = DateTime(
      computedAt.year,
      computedAt.month,
      computedAt.day,
    );
    final windows = <DateTime>{};

    for (final order in orders) {
      if (!PickupCapacityService.countsTowardCapacity(order)) continue;
      final scheduled = order.scheduledAt!;
      if (scheduled.isBefore(todayStart)) continue;
      windows.add(PickupSlotUtils.windowStartFor(scheduled));
    }

    final full = <String>[];
    for (final window in windows) {
      if (isWindowFull(window)) {
        final label = PickupSlotUtils.windowLabel(window);
        if (!full.contains(label)) full.add(label);
      }
    }
    full.sort();
    return full;
  }
}

/// Menghitung & memvalidasi kapasitas pickup per jam.
abstract final class PickupCapacityService {
  static bool countsTowardCapacity(FirestoreOrder order) =>
      PickupSlotUtils.countsTowardCapacity(order);

  static PickupCapacitySnapshot snapshot(
    List<FirestoreOrder> orders, [
    DateTime? now,
  ]) {
    return PickupCapacitySnapshot(
      orders: orders,
      computedAt: now ?? DateTime.now(),
    );
  }

  static void ensureAvailable({
    required List<FirestoreOrder> orders,
    required DateTime scheduledAt,
  }) {
    final windowStart = PickupSlotUtils.windowStartFor(scheduledAt);
    final slot = snapshot(orders).forWindow(windowStart);
    if (slot.isFull) {
      throw PickupCapacityException(
        'Slot ${slot.label} sudah penuh (${PickupSlotConfig.maxOrdersPerHour} pesanan). '
        'Pilih jam lain.',
      );
    }
  }
}
