/// Data pesanan sementara sebelum pembayaran (belum di Firestore).
class PendingCheckout {
  const PendingCheckout({
    required this.orderType,
    required this.customerName,
    this.customerEmail,
    this.scheduledAt,
    this.scheduledTimeLabel,
    this.reservationSeats,
    this.reservationPlace,
  });

  final String orderType;
  final String customerName;
  final String? customerEmail;
  final DateTime? scheduledAt;
  final String? scheduledTimeLabel;
  final int? reservationSeats;
  final String? reservationPlace;
}
