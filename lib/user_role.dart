/// Peran pengguna di Firestore (`users.role`).
abstract final class UserRole {
  static const customer = 'customer';
  static const kasir = 'kasir';
  static const chef = 'chef';

  static String label(String role) {
    switch (role) {
      case kasir:
        return 'Kasir';
      case chef:
        return 'Koki';
      case customer:
        return 'Pelanggan';
      default:
        return role;
    }
  }

  /// Label di form tambah karyawan → nilai `role` di Firestore.
  static String? fromUiLabel(String label) {
    switch (label) {
      case 'Kasir':
        return kasir;
      case 'Koki':
        return chef;
      case 'Pelanggan':
        return customer;
      default:
        return null;
    }
  }
}
