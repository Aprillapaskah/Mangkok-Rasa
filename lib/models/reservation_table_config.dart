import 'package:flutter/material.dart';

/// Definisi kategori meja reservasi & kapasitas maksimum.
class ReservationTableDef {
  const ReservationTableDef({
    required this.id,
    required this.label,
    required this.capacity,
    required this.icon,
  });

  final String id;
  final String label;
  final int capacity;
  final IconData icon;
}

abstract final class ReservationTableConfig {
  static const holdDuration = Duration(hours: 1);

  static const kursi = ReservationTableDef(
    id: 'kursi',
    label: 'Kursi',
    capacity: 8,
    icon: Icons.chair_rounded,
  );

  static const lesehanAtas = ReservationTableDef(
    id: 'lesehan_atas',
    label: 'Lesehan atas',
    capacity: 10,
    icon: Icons.grid_view_rounded,
  );

  static const lesehanBawah = ReservationTableDef(
    id: 'lesehan_bawah',
    label: 'Lesehan bawah',
    capacity: 10,
    icon: Icons.star_rounded,
  );

  static const all = [kursi, lesehanAtas, lesehanBawah];

  static ReservationTableDef? defById(String id) {
    for (final def in all) {
      if (def.id == id) return def;
    }
    return null;
  }

  static ReservationTableDef? defByLabel(String label) {
    final id = normalizeToId(label);
    return defById(id);
  }

  /// Normalisasi teks `reservation_place` dari Firestore ke ID kategori.
  static String normalizeToId(String raw) {
    final n = raw.trim().toLowerCase();
    if (n.isEmpty) return '';
    if (n == 'kursi') return kursi.id;
    if (n.contains('bawah')) return lesehanBawah.id;
    if (n.contains('atas')) return lesehanAtas.id;
    if (n.contains('lesehan')) return lesehanAtas.id;
    return n.replaceAll(' ', '_');
  }

  static String labelForId(String id) =>
      defById(id)?.label ?? id;

  static int capacityForId(String id) =>
      defById(id)?.capacity ?? 0;

  static String canonicalLabel(String raw) {
    final id = normalizeToId(raw);
    return labelForId(id);
  }
}
