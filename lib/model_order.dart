class OrderModel {
  final String id;
  final String namaCustomer;
  final List<String> items;
  final String status;
  final String jenis;
  final DateTime waktuPesan;

  OrderModel({
    required this.id,
    required this.namaCustomer,
    required this.items,
    required this.status,
    required this.jenis,
    required this.waktuPesan,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> data) {
    return OrderModel(
      id: id,
      namaCustomer: data['namaCustomer'] ?? '',
      items: List<String>.from(data['items'] ?? []),
      status: data['status'] ?? 'Disiapkan',
      jenis: data['jenis'] ?? 'pickup',
      waktuPesan: data['waktuPesan'] != null
          ? DateTime.parse(data['waktuPesan'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'namaCustomer': namaCustomer,
      'items': items,
      'status': status,
      'jenis': jenis,
      'waktuPesan': waktuPesan.toIso8601String(),
    };
  }
}
