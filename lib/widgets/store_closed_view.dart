import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../mangkok_ui.dart';

/// Layar / blok saat restoran tutup (bukan kasir).
class StoreClosedView extends StatelessWidget {
  const StoreClosedView({
    super.key,
    this.compact = false,
    this.onBack,
  });

  final bool compact;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 20 : 0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: EdgeInsets.all(compact ? 20 : 32),
          decoration: BoxDecoration(
            color: MangkokBrandColors.card.withValues(alpha: compact ? 0.92 : 0.88),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.28),
            ),
            borderRadius: compact ? BorderRadius.circular(20) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.storefront_rounded,
                size: compact ? 48 : 64,
                color: MangkokBrandColors.orange.withValues(alpha: 0.85),
              ),
              const SizedBox(height: 16),
              Text(
                'Restoran tutup sementara',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: compact ? 16 : 20,
                  fontWeight: FontWeight.w700,
                  color: MangkokBrandColors.cream,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pemesanan dan login pelanggan/koki dinonaktifkan.\n'
                'Kasir dapat masuk untuk membuka restoran.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: compact ? 12 : 14,
                  height: 1.45,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.62),
                ),
              ),
              if (onBack != null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: MangkokGradientButton(
                    label: 'Kembali',
                    onPressed: onBack,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (compact) return content;

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      body: MangkokUi.bodyGradient(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: content,
          ),
        ),
      ),
    );
  }
}
