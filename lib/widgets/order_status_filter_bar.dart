import 'dart:ui';

import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../services/order_service.dart';

/// Bar filter status pesanan (scroll pill futuristik).
class OrderStatusFilterBar extends StatelessWidget {
  const OrderStatusFilterBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.counts,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Map<String, int>? counts;

  static IconData iconFor(String status) {
    switch (status) {
      case OrderService.statusSiap:
        return Icons.check_circle_outline_rounded;
      case OrderService.statusAkanDatang:
        return Icons.directions_walk_rounded;
      case OrderService.statusSelesai:
        return Icons.task_alt_rounded;
      default:
        return Icons.soup_kitchen_rounded;
    }
  }

  static Color accentFor(String status) {
    switch (status) {
      case OrderService.statusSiap:
        return MangkokBrandColors.greenHerb;
      case OrderService.statusAkanDatang:
        return MangkokBrandColors.yellow;
      case OrderService.statusSelesai:
        return MangkokBrandColors.cream.withValues(alpha: 0.55);
      default:
        return MangkokBrandColors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          height: 52,
          decoration: BoxDecoration(
            color: MangkokBrandColors.card.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.18),
            ),
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            itemCount: OrderService.allStatuses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final status = OrderService.allStatuses[index];
              final selected = selectedIndex == index;
              final count = counts?[status] ?? 0;
              final accent = accentFor(status);

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onSelected(index),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: selected
                          ? LinearGradient(
                              colors: [
                                accent.withValues(alpha: 0.45),
                                MangkokBrandColors.orangeDeep
                                    .withValues(alpha: 0.3),
                              ],
                            )
                          : null,
                      border: Border.all(
                        color: selected
                            ? accent.withValues(alpha: 0.75)
                            : MangkokBrandColors.cream.withValues(alpha: 0.1),
                        width: selected ? 1.2 : 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.25),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          iconFor(status),
                          size: 16,
                          color: selected
                              ? MangkokBrandColors.cream
                              : MangkokBrandColors.cream
                                  .withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _label(status),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? MangkokBrandColors.cream
                                : MangkokBrandColors.cream
                                    .withValues(alpha: 0.5),
                          ),
                        ),
                        if (count > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accent
                                  : MangkokBrandColors.surface,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? MangkokBrandColors.black
                                    : MangkokBrandColors.cream
                                        .withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static String _label(String status) {
    if (status == OrderService.statusAkanDatang) return 'Akan datang';
    return status;
  }
}
