import 'package:cloud_firestore/cloud_firestore.dart';
import 'category_model.dart';

class CategoryService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> tambahKategori(CategoryModel kategori) async {
    await _db.collection("kategori_varian").add(
          kategori.toMap(),
        );
  }

  static Future<void> updateKategori(CategoryModel kategori) async {
    await _db
        .collection('kategori_varian')
        .doc(kategori.id)
        .update(kategori.toMap());
  }

  static Future<void> hapusKategori(String id) async {
    await _db.collection('kategori_varian').doc(id).delete();
  }

  /// Hubungkan menu ke dokumen kategori (`menus` berisi ID menu).
  static Future<void> syncMenuToCategories({
    required String menuId,
    required List<String> selectedCategoryNames,
    required List<CategoryModel> allCategories,
  }) async {
    for (final cat in allCategories) {
      final shouldLink = selectedCategoryNames.contains(cat.nama);
      final alreadyLinked = cat.menus.contains(menuId);

      if (shouldLink == alreadyLinked) continue;

      final menus = List<String>.from(cat.menus);
      if (shouldLink) {
        menus.add(menuId);
      } else {
        menus.remove(menuId);
      }

      await updateKategori(
        CategoryModel(
          id: cat.id,
          nama: cat.nama,
          keterangan: cat.keterangan,
          varians: cat.varians,
          menus: menus,
          varianStatus: cat.varianStatus,
          varianHarga: cat.varianHarga,
          tipe: cat.tipe,
        ),
      );
    }
  }

  /// 🔥 STREAM + DEBUG + ANTI CRASH
  static Stream<List<CategoryModel>> streamKategory() {
    return _db.collection("kategori_varian").snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          try {
            return CategoryModel.fromFirestore(
              doc.data(),
              doc.id,
            );
          } catch (e) {
            rethrow;
          }
        }).toList();
      },
    );
  }
}
