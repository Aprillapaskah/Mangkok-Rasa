import '../category_model.dart';

/// Pemetaan kategori varian menu ↔ Firestore (konsisten di tambah/edit).
abstract final class MenuCategoryUtils {
  static bool isWajibTipe(String tipe) =>
      tipe == 'wajib' || tipe == 'single_required';

  static String tipeLabel(String tipe) {
    switch (tipe) {
      case 'wajib':
      case 'single_required':
        return 'Wajib pilih 1';
      case 'optional_single':
        return 'Pilih 1 (opsional)';
      case 'optional_multi':
      case 'multi_optional':
        return 'Bisa pilih banyak';
      default:
        return tipe;
    }
  }

  /// Nama kategori terpilih → list untuk field menu di Firestore.
  static ({List<String> varian, List<String> wajib}) splitForMenuFields({
    required List<String> selectedNames,
    required Map<String, CategoryModel> kategoriByName,
  }) {
    final varian = <String>[];
    final wajib = <String>[];

    for (final nama in selectedNames) {
      final kategori = kategoriByName[nama];
      if (kategori == null) continue;

      if (isWajibTipe(kategori.tipe)) {
        wajib.add(nama);
      } else {
        varian.add(nama);
      }
    }

    return (varian: varian, wajib: wajib);
  }

  static List<String> selectedFromMenu({
    required List<String> kategoriVarian,
    required List<String> kategoriWajib,
  }) {
    return {...kategoriVarian, ...kategoriWajib}.toList();
  }
}
