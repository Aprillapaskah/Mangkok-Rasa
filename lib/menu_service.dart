import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'menu_model.dart';
import 'cloudinary_service.dart';

class MenuService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final CollectionReference _menuCol = _db.collection('menus');

  /// ================= TAMBAH MENU =================
  /// Mengembalikan ID dokumen menu yang baru dibuat.
  static Future<String> addMenu(MenuItemModel menu) async {
    final ref = await _menuCol.add({
      ...menu.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// ================= UPDATE MENU =================
  static Future<void> updateMenu({
    required String id,
    required String title,
    required int price,
    required int kalori,
    required String deskripsi,
    required String grupMenu,
    required List<String> kategoriVarian,
    required List<String> kategoriWajib,
    required bool aktif,
    required String image,
    File? imageFile,
  }) async {
    try {
      String imageUrl = image;

      if (imageFile != null) {
        imageUrl = await uploadImage(imageFile);
      }

      await _menuCol.doc(id).update({
        'title': title,
        'price': price,
        'kalori': kalori,
        'deskripsi': deskripsi,
        'grupMenu': grupMenu,
        'kategoriVarian': kategoriVarian,
        'kategoriWajib': kategoriWajib,
        'aktif': aktif,
        'image': imageUrl,
      });
    } catch (e) {
      throw Exception('Gagal update menu: $e');
    }
  }

  /// ================= HAPUS MENU =================
  static Future<void> deleteMenu(String id) async {
    await _menuCol.doc(id).delete();
  }

  /// ================= UPDATE STATUS =================
  static Future<void> updateStatus(String id, bool aktif) async {
    await _menuCol.doc(id).update({
      'aktif': aktif,
    });
  }

  /// ================= STREAM MENU =================
  static Stream<List<MenuItemModel>> streamMenu() {
    return _menuCol.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return MenuItemModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  /// ================= STREAM GRUP MENU =================
  static Stream<List<String>> streamGrupMenu() {
    return _db.collection('grup_menu').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return data['nama'] ?? '';
          })
          .where((e) => e != '')
          .cast<String>()
          .toList();
    });
  }

  /// ================= UPLOAD GAMBAR (Cloudinary dengan kompresi) =================
  static Future<String> uploadImage(File file) async {
    try {
      return await CloudinaryService.uploadImage(file);
    } catch (e) {
      throw Exception('Upload gambar gagal: $e');
    }
  }
}
