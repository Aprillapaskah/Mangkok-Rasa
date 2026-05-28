import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import 'menu_network_image.dart';

/// Pratinjau bukti pembayaran per pesanan (kasir).
class PaymentProofPreview extends StatelessWidget {
  const PaymentProofPreview({
    super.key,
    required this.proofUrl,
    this.paymentMethod,
    this.customerName,
  });

  final String proofUrl;
  final String? paymentMethod;
  final String? customerName;

  void _openFullScreen(BuildContext context) {
    if (!MenuNetworkImage.hasUrl(proofUrl)) return;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: MangkokBrandColors.card,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bukti transaksi',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                        if (customerName != null &&
                            customerName!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            customerName!.trim(),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: MangkokBrandColors.cream
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                        if (paymentMethod != null &&
                            paymentMethod!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            paymentMethod!.trim(),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: MangkokBrandColors.orange
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    color: MangkokBrandColors.cream,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: MenuNetworkImage(
                  imageUrl: proofUrl,
                  fit: BoxFit.contain,
                  width: MediaQuery.sizeOf(ctx).width - 32,
                  height: MediaQuery.sizeOf(ctx).height * 0.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!MenuNetworkImage.hasUrl(proofUrl)) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 16,
              color: MangkokBrandColors.greenHerb.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 6),
            Text(
              'Bukti transaksi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: MangkokBrandColors.cream.withValues(alpha: 0.75),
              ),
            ),
            if (paymentMethod != null && paymentMethod!.trim().isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                '· ${paymentMethod!.trim()}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: MangkokBrandColors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () => _openFullScreen(context),
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: MenuNetworkImage(
                    imageUrl: proofUrl,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: MangkokBrandColors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          size: 14,
                          color: MangkokBrandColors.cream,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
