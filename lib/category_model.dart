class CategoryModel {
  final String id;
  final String nama;
  final String keterangan;
  final List<String> varians;
  final List<String> menus;
  final Map<String, int> varianHarga;
  final Map<String, bool> varianStatus;
  final String tipe; // 🔥 required | multi | optional

  CategoryModel({
    required this.id,
    required this.nama,
    required this.keterangan,
    required this.varians,
    required this.menus,
    required this.varianStatus,
    required this.varianHarga,
    required this.tipe,
  });

  factory CategoryModel.fromFirestore(Map<String, dynamic> data, String id) {
    return CategoryModel(
      id: id,
      nama: data['nama'] ?? '',
      keterangan: data['keterangan'] ?? '',
      varians: List<String>.from(data['varians'] ?? []),
      menus: (data['menus'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],

      /// ✅ FIX AMBIL TIPE
      tipe: data['tipe'] ?? 'optional',

      /// ✅ STATUS VARIAN (AMAN)
      varianStatus: Map<String, bool>.from(
        (data['varianStatus'] ?? {}).map((key, value) {
          return MapEntry(
            key.toString(),
            value == true,
          );
        }),
      ),

      /// ✅ HARGA VARIAN (ANTI ERROR 🔥)
      varianHarga: Map<String, int>.from(
        (data['varianHarga'] ?? {}).map((key, value) {
          return MapEntry(
            key.toString(),
            (value is int) ? value : int.tryParse(value.toString()) ?? 0,
          );
        }),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "nama": nama,
      "keterangan": keterangan,
      "varians": varians,
      "menus": menus,
      "varianStatus": varianStatus,
      "varianHarga": varianHarga,
      "tipe": tipe, // 🔥 penting
    };
  }
}
