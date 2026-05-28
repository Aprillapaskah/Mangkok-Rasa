import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Status buka/tutup restoran — disimpan di Firestore agar semua perangkat sinkron.
///
/// Dokumen: `settings/store` → field `isOpen` (bool).
/// Buat manual di Firebase Console atau otomatis saat kasir pertama kali mengubah toggle.
abstract final class StoreStatusService {
  static const _collection = 'settings';
  static const _docId = 'store';

  static final _db = FirebaseFirestore.instance;

  /// Cache singkat setelah [prefetch] di `main.dart`.
  static bool? _cachedIsOpen;

  static bool get cachedIsOpen => _cachedIsOpen ?? true;

  /// Dipanggil sekali setelah [Firebase.initializeApp] di `main.dart`.
  static Future<void> prefetch() async {
    try {
      _cachedIsOpen = await fetchIsOpen();
    } catch (e) {
      debugPrint('StoreStatusService.prefetch: $e');
      _cachedIsOpen = true;
    }
  }

  /// Stream realtime — semua halaman bisa dengar perubahan kasir.
  static Stream<bool> streamIsOpen() {
    return _db.collection(_collection).doc(_docId).snapshots().map((snap) {
      final open = snap.data()?['isOpen'] as bool? ?? true;
      _cachedIsOpen = open;
      return open;
    });
  }

  static Future<bool> fetchIsOpen() async {
    final snap = await _db.collection(_collection).doc(_docId).get();
    final open = snap.data()?['isOpen'] as bool? ?? true;
    _cachedIsOpen = open;
    return open;
  }

  /// Hanya kasir (aturan Firestore) yang boleh menulis.
  static Future<void> setIsOpen(bool isOpen) async {
    await _db.collection(_collection).doc(_docId).set(
      {
        'isOpen': isOpen,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    _cachedIsOpen = isOpen;
  }

  static bool roleAllowedWhenClosed(String role) => role == 'kasir';

  static bool canUsePublicFeatures(bool isOpen) => isOpen;

  static bool canLoginWithRole(String role, bool isOpen) =>
      isOpen || roleAllowedWhenClosed(role);
}
