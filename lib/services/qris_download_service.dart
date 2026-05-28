import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

/// Unduh gambar QRIS dari asset ke galeri perangkat.
abstract final class QrisDownloadService {
  static const assetPath = 'assets/images/QRIS-MANGKOKRASA.jpeg';

  static Future<void> saveToGallery() async {
    if (!await Gal.hasAccess()) {
      await Gal.requestAccess();
    }
    if (!await Gal.hasAccess()) {
      throw Exception('Izin galeri diperlukan untuk menyimpan QRIS.');
    }

    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/QRIS-MANGKOKRASA.jpeg');
    await file.writeAsBytes(byteData.buffer.asUint8List());

    await Gal.putImage(file.path, album: 'Mangkok Rasa');
  }
}
