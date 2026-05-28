import 'package:cloud_firestore/cloud_firestore.dart';

class GrupMenuModel {
  final String id;
  final String nama;

  GrupMenuModel({
    required this.id,
    required this.nama,
  });

  factory GrupMenuModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return GrupMenuModel(
      id: doc.id,
      nama: data['nama'] ?? '',
    );
  }
}
