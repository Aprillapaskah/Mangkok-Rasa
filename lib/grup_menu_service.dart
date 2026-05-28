// ignore_for_file: empty_catches

import 'package:cloud_firestore/cloud_firestore.dart';

class GrupMenuService {
  /// FIRESTORE INSTANCE
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// COLLECTION GRUP MENU
  static final CollectionReference _grupMenuCollection =
      _firestore.collection('grup_menu');

  /// COLLECTION MENU
  static final CollectionReference _menuCollection =
      _firestore.collection('menus');

  /// ======================================
  /// STREAM LIST GRUP MENU
  /// ======================================
  static Stream<List<String>> streamGrupMenu() {
    return _grupMenuCollection
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['nama']?.toString() ?? "";
      }).toList();
    });
  }

  /// ======================================
  /// TAMBAH GRUP MENU
  /// ======================================
  static Future<void> tambahGrup(String nama) async {
    if (nama.trim().isEmpty) return;

    await _grupMenuCollection.add({
      'nama': nama,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// ======================================
  /// HAPUS GRUP + SEMUA MENU DIDALAMNYA
  /// ======================================
  static Future<void> hapusGrup(String namaGrup) async {
    try {
      final WriteBatch batch = _firestore.batch();

      /// hapus semua menu dalam grup
      final menuSnapshot =
          await _menuCollection.where('grupMenu', isEqualTo: namaGrup).get();

      for (var doc in menuSnapshot.docs) {
        batch.delete(doc.reference);
      }

      /// hapus grup
      final grupSnapshot =
          await _grupMenuCollection.where('nama', isEqualTo: namaGrup).get();

      for (var doc in grupSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {}
  }

  /// ======================================
  /// EDIT GRUP + UPDATE SEMUA MENU
  /// ======================================
  static Future<void> editGrup(String namaLama, String namaBaru) async {
    if (namaBaru.trim().isEmpty) return;

    try {
      final WriteBatch batch = _firestore.batch();

      /// update semua menu yang pakai grup lama
      final menuSnapshot =
          await _menuCollection.where('grupMenu', isEqualTo: namaLama).get();

      for (var doc in menuSnapshot.docs) {
        batch.update(doc.reference, {'grupMenu': namaBaru});
      }

      /// update grup menu
      final grupSnapshot =
          await _grupMenuCollection.where('nama', isEqualTo: namaLama).get();

      for (var doc in grupSnapshot.docs) {
        batch.update(doc.reference, {'nama': namaBaru});
      }

      await batch.commit();
    } catch (e) {}
  }
}
