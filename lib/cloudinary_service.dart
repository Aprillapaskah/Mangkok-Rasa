import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

enum CloudinaryUploadKind {
  menu,
  paymentProof,
}

/// Upload gambar ke Cloudinary dengan kompresi otomatis.
class CloudinaryService {
  static const _cloudName = 'ddx3b9ucz';
  static const _uploadPreset = 'menu_upload';

  static const _settings = {
    CloudinaryUploadKind.menu: (maxWidth: 800, quality: 75, prefix: 'menu'),
    CloudinaryUploadKind.paymentProof: (
      maxWidth: 1000,
      quality: 68,
      prefix: 'payment_proof',
    ),
  };

  /// Kompres lalu upload gambar menu.
  static Future<String> uploadImage(File imageFile) {
    return _upload(imageFile, CloudinaryUploadKind.menu);
  }

  /// Bukti bayar per pesanan — dikompres agar hemat penyimpanan.
  static Future<String> uploadPaymentProof(File imageFile) {
    return _upload(imageFile, CloudinaryUploadKind.paymentProof);
  }

  static Future<String> _upload(
    File imageFile,
    CloudinaryUploadKind kind,
  ) async {
    Object? lastError;
    for (var attempt = 1; attempt <= 3; attempt++) {
      try {
        return await _uploadOnce(imageFile, kind);
      } catch (e) {
        lastError = e;
        if (attempt < 3) {
          await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
        }
      }
    }
    throw Exception('Upload gambar ke Cloudinary gagal: $lastError');
  }

  static Future<String> _uploadOnce(
    File imageFile,
    CloudinaryUploadKind kind,
  ) async {
    try {
      final config = _settings[kind]!;
      final compressedBytes = await _compressToJpeg(
        imageFile,
        maxWidth: config.maxWidth,
        quality: config.quality,
      );

      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = _uploadPreset;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          compressedBytes,
          filename:
              '${config.prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      );

      final client = http.Client();
      try {
        final response = await client.send(request).timeout(
          const Duration(seconds: 60),
        );

        if (response.statusCode == 200) {
          final resData = await response.stream.bytesToString();
          final data = json.decode(resData);
          return data['secure_url'] as String;
        }

        throw Exception('Upload gagal dengan status ${response.statusCode}');
      } finally {
        client.close();
      }
    } catch (e) {
      throw Exception('Upload gambar ke Cloudinary gagal: $e');
    }
  }

  static Future<Uint8List> _compressToJpeg(
    File file, {
    required int maxWidth,
    required int quality,
  }) async {
    final raw = await file.readAsBytes();
    final decoded = img.decodeImage(raw);

    if (decoded == null) {
      throw Exception('Format gambar tidak didukung.');
    }

    final resized = decoded.width > maxWidth
        ? img.copyResize(decoded, width: maxWidth)
        : decoded;

    return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }
}
