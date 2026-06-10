import 'package:flutter/material.dart';

import '../models/pickup_slot_config.dart';
import '../models/firestore_order.dart';
import '../services/order_service.dart';
import 'order_schedule_utils.dart';

/// Utilitas slot pickup per jam (contoh: 10:00–11:00).
abstract final class PickupSlotUtils {
  static DateTime windowStartFor(DateTime scheduled) => DateTime(
        scheduled.year,
        scheduled.month,
        scheduled.day,
        scheduled.hour,
      );

  static DateTime windowStartForTimeOfDay(TimeOfDay time) {
    final scheduled = OrderScheduleUtils.dateTimeFromTimeOfDay(time);
    return windowStartFor(scheduled);
  }

  static DateTime windowEndFor(DateTime windowStart) =>
      windowStart.add(PickupSlotConfig.slotDuration);

  static bool isInWindow(DateTime scheduled, DateTime windowStart) {
    final start = windowStartFor(scheduled);
    return start == windowStart;
  }

  static String windowLabel(DateTime windowStart) {
    final end = windowEndFor(windowStart);
    return '${_format(windowStart)} - ${_format(end)}';
  }

  static String _format(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';

  static String slotKey(DateTime windowStart) =>
      windowStart.millisecondsSinceEpoch.toString();

  /// Pesanan pickup aktif yang dihitung ke kapasitas slot.
  static bool countsTowardCapacity(FirestoreOrder order) {
    if (order.orderType != 'pickup') return false;
    if (!order.isVisibleToStaff) return false;
    if (order.status == OrderService.statusSelesai) return false;
    return order.scheduledAt != null;
  }
}
