import 'package:cloud_firestore/cloud_firestore.dart';

/// Satu baris item dalam dokumen `orders`.
class OrderItemModel {
  final String menuId;
  final String title;
  final int price;
  final int qty;
  final int total;
  final List<String> varian;

  const OrderItemModel({
    required this.menuId,
    required this.title,
    required this.price,
    required this.qty,
    required this.total,
    this.varian = const [],
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> data) {
    return OrderItemModel(
      menuId: data['menu_id']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      price: _asInt(data['price']),
      qty: _asInt(data['qty']),
      total: _asInt(data['total']),
      varian: data['varian'] is List
          ? (data['varian'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }

  String get varianLabel =>
      varian.isEmpty ? '' : varian.join(', ');

  static int _asInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
}

/// Dokumen koleksi `orders` di Firestore.
class FirestoreOrder {
  final String id;
  final String orderType;
  final List<OrderItemModel> items;
  final int totalPrice;
  final DateTime? createdAt;
  /// Waktu ambil di tempat / reservasi (dari halaman pelanggan).
  final DateTime? scheduledAt;
  final String? scheduledTimeLabel;
  final String status;
  final String customerName;
  final String customerEmail;
  final int reservationSeats;
  final String reservationPlace;
  final String paymentMethod;
  final String paymentProofUrl;
  final DateTime? paymentCompletedAt;

  const FirestoreOrder({
    required this.id,
    required this.orderType,
    required this.items,
    required this.totalPrice,
    this.createdAt,
    this.scheduledAt,
    this.scheduledTimeLabel,
    this.status = 'Disiapkan',
    this.customerName = 'Pelanggan',
    this.customerEmail = '',
    this.reservationSeats = 0,
    this.reservationPlace = '',
    this.paymentMethod = '',
    this.paymentProofUrl = '',
    this.paymentCompletedAt,
  });

  factory FirestoreOrder.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return FirestoreOrder.fromMap(doc.id, doc.data());
  }

  factory FirestoreOrder.fromMap(String id, Map<String, dynamic> data) {
    return FirestoreOrder(
      id: id,
      orderType: data['order_type']?.toString() ??
          data['jenis']?.toString() ??
          'pickup',
      items: _parseItems(data['items']),
      totalPrice: _resolveTotalPrice(data),
      createdAt: _parseDate(data['created_at'] ?? data['waktuPesan']),
      scheduledAt: _parseDate(
        data['scheduled_at'] ??
            data['pickup_time'] ??
            data['jam_pengambilan'] ??
            data['jam_reservasi'],
      ),
      scheduledTimeLabel: data['scheduled_time_label']?.toString() ??
          data['pickup_time_label']?.toString(),
      status: data['status']?.toString() ?? 'Disiapkan',
      customerName: data['customer_name']?.toString() ??
          data['namaCustomer']?.toString() ??
          'Pelanggan',
      customerEmail: data['customer_email']?.toString() ?? '',
      reservationSeats: _asInt(data['reservation_seats']),
      reservationPlace: data['reservation_place']?.toString() ?? '',
      paymentMethod: data['payment_method']?.toString() ?? '',
      paymentProofUrl: data['payment_proof_url']?.toString() ?? '',
      paymentCompletedAt: _parseDate(data['payment_completed_at']),
    );
  }

  bool get hasPaymentProof => paymentProofUrl.trim().isNotEmpty;

  /// Hanya pesanan yang sudah dibayar tampil di kasir/koki.
  bool get isVisibleToStaff =>
      paymentCompletedAt != null ||
      paymentMethod.trim().isNotEmpty ||
      hasPaymentProof;

  static List<OrderItemModel> _parseItems(dynamic raw) {
    if (raw is! List) return [];

    final items = <OrderItemModel>[];
    for (final entry in raw) {
      if (entry is Map) {
        items.add(
          OrderItemModel.fromMap(Map<String, dynamic>.from(entry)),
        );
      } else if (entry is String && entry.isNotEmpty) {
        items.add(
          OrderItemModel(
            menuId: '',
            title: entry,
            price: 0,
            qty: 1,
            total: 0,
          ),
        );
      }
    }
    return items;
  }

  static int _resolveTotalPrice(Map<String, dynamic> data) {
    final explicit = _asInt(data['total_price']);
    if (explicit > 0) return explicit;

    final items = _parseItems(data['items']);
    return items.fold<int>(0, (acc, i) => acc + i.total);
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Nomor pesanan singkat untuk notifikasi & UI (6 karakter terakhir ID).
  String get orderNumberLabel {
    if (id.isEmpty) return '#-';
    if (id.length <= 8) return '#${id.toUpperCase()}';
    return '#${id.substring(id.length - 6).toUpperCase()}';
  }

  String get orderTypeLabel {
    switch (orderType) {
      case 'reservasi':
        return 'Reservasi';
      case 'pickup':
        return 'Ambil di tempat';
      default:
        return orderType;
    }
  }

  String get timeLabel {
    if (scheduledTimeLabel != null && scheduledTimeLabel!.isNotEmpty) {
      return scheduledTimeLabel!;
    }
    if (scheduledAt != null) {
      final t = scheduledAt!;
      return '${t.hour.toString().padLeft(2, '0')}:'
          '${t.minute.toString().padLeft(2, '0')}';
    }
    if (createdAt == null) return '-';
    final t = createdAt!;
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  String get scheduleCaption {
    if (scheduledAt == null && scheduledTimeLabel == null) {
      return 'Pesan';
    }
    return orderType == 'reservasi' ? 'Reservasi' : 'Ambil';
  }

  /// Info lokasi untuk kasir/koki (reservasi: tempat + orang + jam).
  String get serviceDetailLine {
    if (orderType == 'reservasi') {
      final parts = <String>[];
      if (reservationPlace.isNotEmpty) {
        parts.add('Antar ke $reservationPlace');
      }
      if (reservationSeats > 0) {
        parts.add('$reservationSeats orang');
      }
      if (scheduledTimeLabel != null && scheduledTimeLabel!.isNotEmpty) {
        parts.add('Jam $scheduledTimeLabel');
      }
      return parts.isEmpty ? 'Detail reservasi belum lengkap' : parts.join(' · ');
    }
    if (scheduledTimeLabel != null && scheduledTimeLabel!.isNotEmpty) {
      return 'Ambil jam $scheduledTimeLabel';
    }
    return '';
  }

  bool get hasServiceDetail =>
      orderType == 'reservasi' || (scheduledTimeLabel?.isNotEmpty ?? false);
}

/// Ringkasan penjualan untuk halaman keuangan.
class SalesSummary {
  final int totalRevenue;
  final int orderCount;
  final List<MenuSalesRow> menuRows;

  const SalesSummary({
    required this.totalRevenue,
    required this.orderCount,
    required this.menuRows,
  });

  static const empty = SalesSummary(
    totalRevenue: 0,
    orderCount: 0,
    menuRows: [],
  );
}

class MenuSalesRow {
  final String title;
  final int qty;
  final int revenue;

  const MenuSalesRow({
    required this.title,
    required this.qty,
    required this.revenue,
  });
}
