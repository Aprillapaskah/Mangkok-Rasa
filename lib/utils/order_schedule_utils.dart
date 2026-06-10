import 'package:flutter/material.dart';

import '../models/firestore_order.dart';
import '../services/order_service.dart';

/// Logika jadwal ambil/reservasi & peringatan dapur (15 menit sebelumnya).
abstract final class OrderScheduleUtils {
  static const urgentLeadMinutes = 15;

  /// Ubah [TimeOfDay] hari ini; jika sudah lewat, besok.
  static DateTime dateTimeFromTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Slot hari ini yang sudah lewat tidak boleh dipilih.
  static bool isTimeSlotPast(TimeOfDay time, [DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final slot = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return !slot.isAfter(now);
  }

  /// Peringatan aktif: ≤15 menit sebelum jadwal & belum selesai.
  static bool needsUrgentPrep(FirestoreOrder order) {
    final at = order.scheduledAt;
    if (at == null) return false;
    if (order.status == OrderService.statusSelesai) return false;

    final remaining = at.difference(DateTime.now());
    return remaining.inMinutes <= urgentLeadMinutes &&
        remaining.inSeconds > 0;
  }

  static bool isPastScheduled(FirestoreOrder order) {
    final at = order.scheduledAt;
    if (at == null) return false;
    if (order.status == OrderService.statusSelesai) return false;
    return at.isBefore(DateTime.now());
  }

  static String urgencyMessage(FirestoreOrder order) {
    final at = order.scheduledAt!;
    final remaining = at.difference(DateTime.now());
    final jam = order.scheduledTimeLabel ?? _formatDateTime(at);
    final jenis = order.orderType == 'reservasi' ? 'reservasi' : 'pengambilan';

    if (remaining.inSeconds <= 0) {
      return 'Waktu $jenis ($jam) sudah lewat — segera selesaikan pesanan!';
    }
    final menit = remaining.inMinutes;
    if (menit <= 0) {
      return 'Kurang dari 1 menit lagi $jenis ($jam) — segera buat pesanan!';
    }
    return '⏰ $menit menit lagi $jenis ($jam) — segera buat pesanan!';
  }

  static String _formatDateTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  /// Apakah pesanan punya jadwal ambil/penyajian (untuk antrian dapur/kasir).
  static bool hasScheduledService(FirestoreOrder order) {
    return order.scheduledAt != null ||
        (order.scheduledTimeLabel?.trim().isNotEmpty ?? false);
  }

  /// Jadwal efektif untuk sorting — selaras dengan [FirestoreOrder.timeLabel].
  static DateTime effectiveScheduleForQueue(FirestoreOrder order) {
    final at = order.scheduledAt;
    if (at != null) return at;

    final fromLabel = scheduleDateTimeFromLabel(order.scheduledTimeLabel);
    if (fromLabel != null) return fromLabel;

    return order.createdAt ?? DateTime(9999, 12, 31);
  }

  /// Parse label jam (mis. `10:00`) menjadi [DateTime] terdekat.
  static DateTime? scheduleDateTimeFromLabel(String? label) {
    if (label == null) return null;
    final trimmed = label.trim();
    if (trimmed.isEmpty) return null;

    final direct = DateTime.tryParse(trimmed);
    if (direct != null) return direct;

    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(trimmed);
    if (match == null) return null;

    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    return dateTimeFromTimeOfDay(TimeOfDay(hour: hour, minute: minute));
  }
}
