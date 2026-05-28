import '../models/pending_checkout.dart';
import 'customer_profile_service.dart';

/// Konteks checkout aktif (draft + id pesanan setelah dibayar).
class OrderCheckoutContext {
  OrderCheckoutContext._();

  static final OrderCheckoutContext instance = OrderCheckoutContext._();

  String? lastOrderId;
  String? orderType;
  bool isKasirOrder = false;
  String? kasirStaffName;
  PendingCheckout? pendingCheckout;

  /// Target harian dari alur hitung kalori (null = bukan pesanan kalori).
  double? calorieTargetDaily;

  bool get isCalorieCheckout => calorieTargetDaily != null;

  bool get hasPendingCheckout => pendingCheckout != null;

  /// Pelanggan memesan sendiri.
  void beginCheckout(String type) {
    isKasirOrder = false;
    kasirStaffName = null;
    calorieTargetDaily = null;
    orderType = type;
    lastOrderId = null;
    pendingCheckout = null;
  }

  /// Pesanan via rekomendasi kalori (reservasi / ambil di tempat).
  void beginCalorieCheckout(String type, double dailyKalori) {
    beginCheckout(type);
    calorieTargetDaily = dailyKalori;
  }

  /// Kasir memesan untuk pelanggan (nama kasir diambil dari profil login).
  Future<void> beginKasirCheckout(String type) async {
    isKasirOrder = true;
    calorieTargetDaily = null;
    orderType = type;
    lastOrderId = null;
    pendingCheckout = null;

    final profile = await CustomerProfileService.fetchProfile();
    kasirStaffName = profile?.displayName ?? 'Kasir';
  }

  void setPendingCheckout(PendingCheckout draft) {
    pendingCheckout = draft;
    orderType = draft.orderType;
    lastOrderId = null;
  }

  void clearPendingCheckout() {
    pendingCheckout = null;
  }

  /// Format simpan ke Firestore: `Kasir Budi - Andi` atau hanya nama pelanggan.
  String customerNameForDatabase(String guestName) {
    final guest = guestName.trim();
    if (guest.isEmpty) return 'Pelanggan';

    if (isKasirOrder &&
        kasirStaffName != null &&
        kasirStaffName!.trim().isNotEmpty) {
      return '${kasirStaffName!.trim()} - $guest';
    }
    return guest;
  }

  void setLastOrder({required String orderId, required String orderType}) {
    lastOrderId = orderId;
    this.orderType = orderType;
    pendingCheckout = null;
  }

  void clear() {
    lastOrderId = null;
    orderType = null;
    isKasirOrder = false;
    kasirStaffName = null;
    calorieTargetDaily = null;
    pendingCheckout = null;
  }
}
