import 'package:flutter/material.dart';

import '../models/firestore_order.dart';
import '../price_format.dart';
import '../services/order_service.dart';
import '../mangkok_brand_colors.dart';
import '../utils/order_schedule_utils.dart';
import 'payment_proof_preview.dart';

/// Kartu pesanan dari Firestore (dapur & kasir).
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.onStatusChanged,
    this.showCustomer = true,
    this.showScheduleUrgent = false,
    this.showPaymentProof = false,
  });

  final FirestoreOrder order;
  final ValueChanged<String>? onStatusChanged;
  final bool showCustomer;
  final bool showScheduleUrgent;
  final bool showPaymentProof;

  Color _statusColor(String status) {
    switch (status) {
      case OrderService.statusSiap:
        return MangkokBrandColors.greenHerb;
      case OrderService.statusSelesai:
        return MangkokBrandColors.cream.withValues(alpha: 0.5);
      case OrderService.statusAkanDatang:
        return MangkokBrandColors.yellow;
      default:
        return MangkokBrandColors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgent = showScheduleUrgent &&
        (OrderScheduleUtils.needsUrgentPrep(order) ||
            OrderScheduleUtils.isPastScheduled(order));
    final borderColor = urgent
        ? MangkokBrandColors.orange
        : MangkokBrandColors.orange.withValues(alpha: 0.22);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: urgent ? 1.6 : 1,
        ),
        boxShadow: urgent
            ? [
                BoxShadow(
                  color: MangkokBrandColors.orange.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (urgent) _urgentBanner(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showCustomer) _customerBlock(),
                    if (showCustomer) const SizedBox(height: 4),
                    Text(
                      order.orderTypeLabel,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                      ),
                    ),
                    if (order.hasServiceDetail) ...[
                      const SizedBox(height: 8),
                      _serviceDetailChip(),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (order.scheduledAt != null ||
                      order.scheduledTimeLabel != null)
                    Text(
                      order.scheduleCaption,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                      ),
                    ),
                  Text(
                    order.timeLabel,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: urgent
                          ? MangkokBrandColors.orange
                          : MangkokBrandColors.yellow,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    PriceFormat.rupiah(order.totalPrice),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      color: MangkokBrandColors.yellow,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...order.items.map(_itemLine),
          if (showPaymentProof && order.hasPaymentProof) ...[
            const SizedBox(height: 12),
            PaymentProofPreview(
              proofUrl: order.paymentProofUrl,
              paymentMethod: order.paymentMethod,
              customerName: order.customerName,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(order.status).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _statusColor(order.status).withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _statusColor(order.status),
                  ),
                ),
              ),
              const Spacer(),
              if (onStatusChanged != null)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.7),
                  ),
                  color: MangkokBrandColors.card,
                  onSelected: onStatusChanged,
                  itemBuilder: (_) => OrderService.allStatuses
                      .map(
                        (s) => PopupMenuItem(
                          value: s,
                          child: Text(
                            s,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: MangkokBrandColors.cream,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _urgentBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: MangkokBrandColors.orangeDeep.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: MangkokBrandColors.yellow,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              OrderScheduleUtils.urgencyMessage(order),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: MangkokBrandColors.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceDetailChip() {
    final isReservasi = order.orderType == 'reservasi';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isReservasi
            ? MangkokBrandColors.yellow.withValues(alpha: 0.12)
            : MangkokBrandColors.greenHerb.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isReservasi
              ? MangkokBrandColors.yellow.withValues(alpha: 0.4)
              : MangkokBrandColors.greenHerb.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isReservasi ? Icons.room_service_rounded : Icons.shopping_bag_outlined,
            size: 16,
            color: isReservasi
                ? MangkokBrandColors.yellow
                : MangkokBrandColors.greenHerb,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              order.serviceDetailLine,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: MangkokBrandColors.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _customerBlock() {
    final email = order.customerEmail.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          order.customerName,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: MangkokBrandColors.cream,
          ),
        ),
        if (email.isNotEmpty) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(
                Icons.email_outlined,
                size: 13,
                color: MangkokBrandColors.cream.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  email,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _itemLine(OrderItemModel item) {
    final varian = item.varianLabel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${item.qty}x',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: MangkokBrandColors.orange.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: MangkokBrandColors.cream,
                  ),
                ),
                if (varian.isNotEmpty)
                  Text(
                    varian,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            PriceFormat.rupiah(item.total),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MangkokBrandColors.cream.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
