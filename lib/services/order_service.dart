import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../cart_controller.dart';
import '../models/firestore_order.dart';
import '../models/reservation_table_config.dart';
import '../services/pickup_capacity_service.dart';
import '../services/reservation_capacity_service.dart';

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

  static void _ensureAuthenticated() {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception(
        'Sesi login habis. Keluar lalu masuk kembali sebelum membayar.',
      );
    }
  }

  /// Ambil pesanan pickup/reservasi lalu hitung kapasitas (hanya koleksi orders).
  static Future<List<FirestoreOrder>> _fetchOrdersByType(String orderType) async {
    final snap = await _col.where('order_type', isEqualTo: orderType).get();
    return snap.docs.map(FirestoreOrder.fromDoc).toList();
  }

  /// Stream realtime pesanan (`orders.snapshots()`).
  ///
  /// Urutan default: prioritas status → created_at terbaru.
  /// Halaman dapur/kasir menerapkan [OrderQueueSortUtils] setelah filter tab.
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

  /// Stream satu pesanan untuk halaman detail pelanggan.
  static Stream<FirestoreOrder?> streamOrder(String orderId) {
    return _col.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;
      return FirestoreOrder.fromMap(doc.id, data);
    });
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

    _ensureAuthenticated();

    if (orderType == 'reservasi') {
      if (scheduledAt == null) {
        throw Exception('Jadwal reservasi belum dipilih.');
      }
      if (reservationPlace == null || reservationPlace.trim().isEmpty) {
        throw Exception('Tempat duduk belum dipilih.');
      }
      return _createReservationOrder(
        cartItems: cartItems,
        customerName: customerName,
        customerEmail: customerEmail,
        paymentMethod: paymentMethod,
        proofUrl: proofUrl,
        scheduledAt: scheduledAt,
        scheduledTimeLabel: scheduledTimeLabel,
        reservationSeats: reservationSeats,
        reservationPlace: reservationPlace,
      );
    }

    if (orderType == 'pickup') {
      if (scheduledAt == null) {
        throw Exception('Jam pengambilan belum dipilih.');
      }
      return _createPickupOrder(
        cartItems: cartItems,
        customerName: customerName,
        customerEmail: customerEmail,
        paymentMethod: paymentMethod,
        proofUrl: proofUrl,
        scheduledAt: scheduledAt,
        scheduledTimeLabel: scheduledTimeLabel,
      );
    }

    final data = _buildOrderData(
      orderType: orderType,
      cartItems: cartItems,
      customerName: customerName,
      customerEmail: customerEmail,
      paymentMethod: paymentMethod,
      proofUrl: proofUrl,
      scheduledAt: scheduledAt,
      scheduledTimeLabel: scheduledTimeLabel,
    );

    final ref = await _col.add(data);
    return ref.id;
  }

  static Future<String> _createReservationOrder({
    required List<CartItem> cartItems,
    required String customerName,
    String? customerEmail,
    required String paymentMethod,
    String? proofUrl,
    required DateTime scheduledAt,
    String? scheduledTimeLabel,
    int? reservationSeats,
    required String reservationPlace,
  }) async {
    final tableDef = ReservationTableConfig.defByLabel(reservationPlace);
    if (tableDef == null) {
      throw ReservationCapacityException('Kategori meja tidak valid.');
    }

    final data = _buildOrderData(
      orderType: 'reservasi',
      cartItems: cartItems,
      customerName: customerName,
      customerEmail: customerEmail,
      paymentMethod: paymentMethod,
      proofUrl: proofUrl,
      scheduledAt: scheduledAt,
      scheduledTimeLabel: scheduledTimeLabel,
      reservationSeats: reservationSeats,
      reservationPlace: tableDef.label,
    );

    final existing = await _fetchOrdersByType('reservasi');
    ReservationCapacityService.ensureAvailable(
      orders: existing,
      reservationPlace: tableDef.label,
      scheduledAt: scheduledAt,
    );

    final ref = await _col.add(data);
    return ref.id;
  }

  static Future<String> _createPickupOrder({
    required List<CartItem> cartItems,
    required String customerName,
    String? customerEmail,
    required String paymentMethod,
    String? proofUrl,
    required DateTime scheduledAt,
    String? scheduledTimeLabel,
  }) async {
    final data = _buildOrderData(
      orderType: 'pickup',
      cartItems: cartItems,
      customerName: customerName,
      customerEmail: customerEmail,
      paymentMethod: paymentMethod,
      proofUrl: proofUrl,
      scheduledAt: scheduledAt,
      scheduledTimeLabel: scheduledTimeLabel,
    );

    final existing = await _fetchOrdersByType('pickup');
    PickupCapacityService.ensureAvailable(
      orders: existing,
      scheduledAt: scheduledAt,
    );

    final ref = await _col.add(data);
    return ref.id;
  }

  static Map<String, dynamic> _buildOrderData({
    required String orderType,
    required List<CartItem> cartItems,
    required String customerName,
    String? customerEmail,
    required String paymentMethod,
    String? proofUrl,
    DateTime? scheduledAt,
    String? scheduledTimeLabel,
    int? reservationSeats,
    String? reservationPlace,
  }) {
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

    return {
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
