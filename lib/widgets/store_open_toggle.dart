import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../services/store_status_service.dart';

/// Toggle buka/tutup restoran — hanya untuk halaman kasir.
class StoreOpenToggle extends StatelessWidget {
  const StoreOpenToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: StoreStatusService.streamIsOpen(),
      builder: (context, snapshot) {
        final isOpen = snapshot.data ?? true;
        final loading = !snapshot.hasData;

        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isOpen
                      ? [
                          MangkokBrandColors.greenHerb.withValues(alpha: 0.22),
                          MangkokBrandColors.card.withValues(alpha: 0.9),
                        ]
                      : [
                          MangkokBrandColors.orangeDeep.withValues(alpha: 0.28),
                          MangkokBrandColors.card.withValues(alpha: 0.9),
                        ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isOpen
                      ? MangkokBrandColors.greenHerb.withValues(alpha: 0.55)
                      : MangkokBrandColors.orange.withValues(alpha: 0.55),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isOpen
                            ? MangkokBrandColors.greenHerb
                            : MangkokBrandColors.orange)
                        .withValues(alpha: 0.2),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    isOpen ? Icons.store_rounded : Icons.store_mall_directory_outlined,
                    color: isOpen
                        ? MangkokBrandColors.greenHerb
                        : MangkokBrandColors.orange,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isOpen ? 'Restoran BUKA' : 'Restoran TUTUP',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isOpen
                              ? 'Pelanggan & koki dapat masuk dan memesan'
                              : 'Hanya kasir yang dapat login',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: MangkokBrandColors.cream.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (loading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: MangkokBrandColors.orange,
                      ),
                    )
                  else
                    Switch.adaptive(
                      value: isOpen,
                      activeThumbColor: MangkokBrandColors.cream,
                      activeTrackColor: MangkokBrandColors.greenHerb,
                      inactiveThumbColor: MangkokBrandColors.cream,
                      inactiveTrackColor: MangkokBrandColors.orangeDeep,
                      onChanged: (value) async {
                        try {
                          await StoreStatusService.setIsOpen(value);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Gagal mengubah status: $e',
                                style: const TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
