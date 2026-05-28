import 'package:cloud_firestore/cloud_firestore.dart';

import '../cart_controller.dart';
import '../models/firestore_order.dart';

abstract final class OrderService {
  static const statusDisiapkan = 'Disiapkan';
  static const statusSiap = 'Siap';
  static const statusAkanDatang = 'Akan Datang';
  static const statusSelesai = 'Selesai';

  static const allStatuses = [
    statusDisiapkan,
    statusSiap,
    statusAkanDatang,
    statusSelesai,
  ];

  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('orders');

  /// Stream semua order; filter opsional per `order_type`.
  static Stream<List<FirestoreOrder>> streamOrders({String? orderType}) {
    return _col.snapshots().map((snapshot) {
      var list = snapshot.docs
          .map(FirestoreOrder.fromDoc)
          .toList();

      if (orderType != null) {
        list = list.where((o) => o.orderType == orderType).toList();
      }

      list = list.where((o) => o.isVisibleToStaff).toList();

      list.sort((a, b) {
        final pa = _statusPriority(a.status);
        final pb = _statusPriority(b.status);
        if (pa != pb) return pa.compareTo(pb);
        return (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0));
      });

      return list;
    });
  }

  static int _statusPriority(String status) {
    switch (status) {
      case statusDisiapkan:
        return 0;
      case statusSiap:
        return 1;
      case statusAkanDatang:
        return 2;
      case statusSelesai:
        return 3;
      default:
        return 99;
    }
  }

  static Future<void> updateStatus(String orderId, String status) async {
    await _col.doc(orderId).update({'status': status});
  }

  /// Simpan jadwal ambil/reservasi setelah pelanggan memilih jam.
  static Future<void> updateSchedule({
    required String orderId,
    required DateTime scheduledAt,
    String? customerName,
    String? customerEmail,
    String? scheduledTimeLabel,
    Map<String, dynamic>? extra,
  }) async {
    final data = <String, dynamic>{
      'scheduled_at': Timestamp.fromDate(scheduledAt),
      if (scheduledTimeLabel != null)
        'scheduled_time_label': scheduledTimeLabel,
      if (customerName != null && customerName.trim().isNotEmpty)
        'customer_name': customerName.trim(),
      if (customerEmail != null && customerEmail.trim().isNotEmpty)
        'customer_email': customerEmail.trim(),
      ...?extra,
    };
    await _col.doc(orderId).update(data);
  }

  /// Buat pesanan di Firestore setelah pembayaran (dan bukti jika ada).
  static Future<String> createPaidOrderFromCart({
    required String orderType,
    required List<CartItem> cartItems,
    required String customerName,
    required String paymentMethod,
    String? customerEmail,
    String? proofUrl,
    DateTime? scheduledAt,
    String? scheduledTimeLabel,
    int? reservationSeats,
    String? reservationPlace,
  }) async {
    if (cartItems.isEmpty) {
      throw Exception('Keranjang kosong.');
    }

    final items = cartItems
        .map(
          (item) => {
            'menu_id': item.menu.id,
            'title': item.menu.title,
            'qty': item.qty,
            'price': item.menu.price,
            'varian': item.varian,
            'total': item.totalPrice,
          },
        )
        .toList();

    final total = cartItems.fold<int>(0, (acc, i) => acc + i.totalPrice);

    final data = <String, dynamic>{
      'order_type': orderType,
      'items': items,
      'total_price': total,
      'created_at': FieldValue.serverTimestamp(),
      'status': statusDisiapkan,
      'customer_name': customerName.trim().isNotEmpty
          ? customerName.trim()
          : 'Pelanggan',
      if (customerEmail != null && customerEmail.trim().isNotEmpty)
        'customer_email': customerEmail.trim(),
      if (scheduledAt != null)
        'scheduled_at': Timestamp.fromDate(scheduledAt),
      if (scheduledTimeLabel != null && scheduledTimeLabel.isNotEmpty)
        'scheduled_time_label': scheduledTimeLabel,
      if (orderType == 'reservasi') ...{
        if (reservationSeats != null && reservationSeats > 0)
          'reservation_seats': reservationSeats,
        if (reservationPlace != null && reservationPlace.trim().isNotEmpty)
          'reservation_place': reservationPlace.trim(),
      },
      'payment_method': paymentMethod.trim(),
      if (proofUrl != null && proofUrl.isNotEmpty) 'payment_proof_url': proofUrl,
      'payment_completed_at': FieldValue.serverTimestamp(),
    };

    final ref = await _col.add(data);
    return ref.id;
  }

  /// Hitung ringkasan penjualan dari daftar order (sudah difilter tanggal).
  static SalesSummary buildSalesSummary(List<FirestoreOrder> orders) {
    if (orders.isEmpty) return SalesSummary.empty;

    final menuAgg = <String, ({String title, int qty, int revenue})>{};
    var revenue = 0;

    for (final order in orders) {
      revenue += order.totalPrice;
      for (final item in order.items) {
        final key = item.menuId.isNotEmpty ? item.menuId : item.title;
        final prev = menuAgg[key];
        menuAgg[key] = (
          title: item.title.isNotEmpty ? item.title : key,
          qty: (prev?.qty ?? 0) + item.qty,
          revenue: (prev?.revenue ?? 0) + item.total,
        );
      }
    }

    final rows = menuAgg.values
        .map(
          (e) => MenuSalesRow(
            title: e.title,
            qty: e.qty,
            revenue: e.revenue,
          ),
        )
        .toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return SalesSummary(
      totalRevenue: revenue,
      orderCount: orders.length,
      menuRows: rows,
    );
  }

  /// Filter order berdasarkan chip keuangan.
  static List<FirestoreOrder> filterByDateRange(
    List<FirestoreOrder> orders,
    int filterIndex,
  ) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));

    return orders.where((order) {
      final date = order.createdAt;
      if (date == null) return filterIndex == 0;

      switch (filterIndex) {
        case 0:
          return !date.isBefore(todayStart);
        case 1:
          return !date.isBefore(yesterdayStart) && date.isBefore(todayStart);
        case 2:
          return date.isAfter(todayStart.subtract(const Duration(days: 7)));
        case 3:
          return date.isAfter(todayStart.subtract(const Duration(days: 30)));
        default:
          return true;
      }
    }).toList();
  }
}
