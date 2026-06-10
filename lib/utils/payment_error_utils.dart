/// Pesan error pembayaran yang mudah dibaca pengguna.
abstract final class PaymentErrorUtils {
  static String format(Object error) {
    final text = error.toString();

    if (text.contains('permission-denied')) {
      return 'Akses ditolak. Pastikan Anda sudah login dan '
          'aturan Firestore sudah di-deploy (firebase deploy --only firestore:rules).';
    }
    if (text.contains('Cloudinary') ||
        text.contains('Connection reset') ||
        text.contains('SocketException')) {
      return 'Gagal mengunggah bukti pembayaran. Periksa koneksi internet '
          'dan coba lagi.';
    }
    if (text.contains('penuh')) {
      return text.replaceFirst('Exception: ', '').replaceFirst('PickupCapacityException: ', '').replaceFirst('ReservationCapacityException: ', '');
    }
    if (text.contains('Keranjang kosong')) {
      return 'Keranjang kosong. Ulangi dari menu.';
    }
    if (text.contains('Data pesanan tidak lengkap')) {
      return 'Data pesanan tidak lengkap. Ulangi dari keranjang.';
    }

    return text
        .replaceFirst('Exception: ', '')
        .replaceFirst('FirebaseException: ', '');
  }
}
