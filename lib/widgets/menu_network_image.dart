import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';

/// Gambar menu dari URL Cloudinary — bekerja di debug **dan** release APK.
///
/// Penyebab spinner di release: `CachedNetworkImage` tanpa dimensi eksplisit
/// tidak bisa menentukan ukurannya → pakai `LayoutBuilder` agar selalu ada
/// constraint nyata sebelum request gambar dilakukan.
class MenuNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  /// Ukuran eksplisit (opsional). Jika null, widget mengisi area parent.
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const MenuNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  static bool hasUrl(String url) => url.trim().isNotEmpty;

  /// Tambah optimasi Cloudinary agar ukuran file lebih kecil.
  static String _optimizeUrl(String raw) {
    final url = raw.trim();
    if (url.isEmpty) return url;
    if (url.contains('res.cloudinary.com') &&
        url.contains('/upload/') &&
        !url.contains('/upload/w_')) {
      return url.replaceFirst('/upload/', '/upload/w_600,q_auto,f_auto/');
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    Widget result;

    if (!hasUrl(imageUrl)) {
      result = _placeholder();
    } else {
      final url = _optimizeUrl(imageUrl);
      result = LayoutBuilder(
        builder: (context, constraints) {
          // Ambil ukuran nyata dari constraint parent.
          // Ini yang membuat gambar muncul di release APK —
          // release mode menerapkan layout lebih ketat dari debug.
          final w = (width != null && width!.isFinite)
              ? width!
              : (constraints.maxWidth.isFinite ? constraints.maxWidth : 300.0);
          final h = (height != null && height!.isFinite)
              ? height!
              : (constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : 300.0);

          return CachedNetworkImage(
            imageUrl: url,
            width: w,
            height: h,
            fit: fit,
            memCacheWidth: (w * MediaQuery.devicePixelRatioOf(context))
                .clamp(100, 1200)
                .toInt(),
            fadeInDuration: const Duration(milliseconds: 250),
            fadeOutDuration: Duration.zero,
            placeholder: (_, __) => _loadingBox(w, h),
            errorWidget: (_, __, ___) => _placeholder(w, h),
          );
        },
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: result);
    }
    return result;
  }

  Widget _placeholder([double? w, double? h]) {
    return Container(
      width: w,
      height: h,
      color: MangkokBrandColors.surface,
      alignment: Alignment.center,
      child: Icon(
        Icons.fastfood_rounded,
        color: MangkokBrandColors.yellow.withValues(alpha: 0.5),
        size: 36,
      ),
    );
  }

  Widget _loadingBox(double w, double h) {
    return Container(
      width: w,
      height: h,
      color: MangkokBrandColors.surface,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: MangkokBrandColors.orange,
        ),
      ),
    );
  }
}
