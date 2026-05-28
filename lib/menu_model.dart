class MenuItemModel {
  final String id;
  final String title;
  final int price;
  final String image;
  final bool aktif;
  final String grupMenu;
  final String deskripsi;
  final int kalori;
  final List<String> kategoriVarian;
  final bool isVarianRequired;
  final List<String> kategoriWajib;

  MenuItemModel({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.aktif = true,
    this.grupMenu = '',
    required this.deskripsi,
    required this.kalori,
    this.kategoriVarian = const [],
    this.isVarianRequired = false,
    required this.kategoriWajib,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'image': image,
      'aktif': aktif,
      'grupMenu': grupMenu,
      'deskripsi': deskripsi,
      'kalori': kalori,

      /// ✅ TAMBAHAN
      'kategoriVarian': kategoriVarian,
      'kategoriWajib': kategoriWajib,

      'createdAt': DateTime.now(),
    };
  }

  factory MenuItemModel.fromMap(String id, Map<String, dynamic> data) {
    return MenuItemModel(
      id: id,
      title: data['title'] ?? '',
      price: data['price'] ?? 0,
      image: data['image'] ?? '',
      aktif: data['aktif'] ?? true,
      grupMenu: data['grupMenu'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      kalori: data['kalori'] ?? 0,
      kategoriVarian: data['kategoriVarian'] != null
          ? List<String>.from(data['kategoriVarian'])
          : [],
      kategoriWajib: List<String>.from(data['kategoriWajib'] ?? []),
    );
  }
}
