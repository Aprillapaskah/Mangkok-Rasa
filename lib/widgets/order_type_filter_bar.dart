import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';

/// Tab filter jenis pesanan (glass + neon) — Semua / Reservasi / Ambil.
class OrderTypeFilterBar extends StatelessWidget {
  const OrderTypeFilterBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.icons,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<IconData>? icons;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: MangkokBrandColors.card.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: List.generate(labels.length, (index) {
              final selected = selectedIndex == index;
              final icon = icons != null && index < icons!.length
                  ? icons![index]
                  : null;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onSelected(index),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: selected
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    MangkokBrandColors.orange,
                                    MangkokBrandColors.orangeDeep,
                                  ],
                                )
                              : null,
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : MangkokBrandColors.cream
                                    .withValues(alpha: 0.1),
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: MangkokBrandColors.orange
                                        .withValues(alpha: 0.35),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (icon != null) ...[
                              Icon(
                                icon,
                                size: 16,
                                color: selected
                                    ? MangkokBrandColors.cream
                                    : MangkokBrandColors.cream
                                        .withValues(alpha: 0.45),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                labels[index],
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? MangkokBrandColors.cream
                                      : MangkokBrandColors.cream
                                          .withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
