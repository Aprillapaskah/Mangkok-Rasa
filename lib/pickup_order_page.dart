// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'cart_controller.dart';
import 'price_format.dart';
import 'payment_page.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/firestore_order.dart';
import 'models/pickup_slot_config.dart';
import 'models/pending_checkout.dart';
import 'services/order_checkout_context.dart';
import 'services/order_service.dart';
import 'services/pickup_capacity_service.dart';
import 'utils/order_schedule_utils.dart';
import 'widgets/checkout_customer_name_section.dart';
import 'widgets/customer_order_notification_scope.dart';
import 'widgets/pickup_capacity_overview.dart';

class PickupOrderPage extends StatefulWidget {
  const PickupOrderPage({super.key});

  @override
  State<PickupOrderPage> createState() => _PickupOrderPageState();
}

class _PickupOrderPageState extends State<PickupOrderPage> {
  TimeOfDay? selectedTime;
  Timer? _refreshTimer;
  final _customerNameKey = GlobalKey<CheckoutCustomerNameSectionState>();

  final cart = CartController.instance;

  bool get _nameSectionReady =>
      OrderCheckoutContext.instance.isKasirOrder ||
      (_customerNameKey.currentState?.isReady ?? false);

  bool _canProceedToPayment(List<FirestoreOrder> pickupOrders) {
    final time = selectedTime;
    if (!_nameSectionReady || time == null) return false;
    if (OrderScheduleUtils.isTimeSlotPast(time)) return false;

    final snap = PickupCapacityService.snapshot(pickupOrders);
    return !snap.forTimeOfDay(time).isFull;
  }

  List<TimeOfDay> getAvailableTimes() {
    final times = <TimeOfDay>[];
    for (int hour = 10; hour <= 19; hour++) {
      for (final minute in [0, 30]) {
        if (hour == 19 && minute > 0) continue;
        times.add(TimeOfDay(hour: hour, minute: minute));
      }
    }
    return times;
  }

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void pickTime(List<FirestoreOrder> pickupOrders) {
    final times = getAvailableTimes();
    final snap = PickupCapacityService.snapshot(pickupOrders);

    showModalBottomSheet(
      context: context,
      backgroundColor: MangkokBrandColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListView(
          padding: const EdgeInsets.all(10),
          children: times.map((time) {
            final isSelected = selectedTime?.hour == time.hour &&
                selectedTime?.minute == time.minute;
            final isPast = OrderScheduleUtils.isTimeSlotPast(time);
            final slot = snap.forTimeOfDay(time);
            final isFull = !isPast && slot.isFull;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: MangkokBrandColors.card,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  enabled: !isPast && !isFull,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isPast
                          ? MangkokBrandColors.cream.withValues(alpha: 0.08)
                          : isFull
                              ? MangkokBrandColors.orange.withValues(alpha: 0.35)
                              : isSelected
                                  ? MangkokBrandColors.orange
                                  : MangkokBrandColors.cream
                                      .withValues(alpha: 0.12),
                    ),
                  ),
                  title: Text(
                    time.format(context),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: isPast || isFull
                          ? MangkokBrandColors.cream.withValues(alpha: 0.3)
                          : MangkokBrandColors.cream,
                    ),
                  ),
                  subtitle: isPast
                      ? Text(
                          'Sudah lewat',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: MangkokBrandColors.cream
                                .withValues(alpha: 0.35),
                          ),
                        )
                      : isFull
                          ? Text(
                              'Penuh · Slot ${slot.label}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: MangkokBrandColors.orange
                                    .withValues(alpha: 0.85),
                              ),
                            )
                          : Text(
                              '${slot.remaining}/${slot.capacity} tersisa · ${slot.label}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: MangkokBrandColors.greenHerb
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                  trailing: isSelected && !isPast && !isFull
                      ? const Icon(
                          Icons.check_rounded,
                          color: MangkokBrandColors.orange,
                        )
                      : isFull
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: MangkokBrandColors.orange
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Text(
                                'Penuh',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: MangkokBrandColors.orange,
                                ),
                              ),
                            )
                          : null,
                  onTap: isPast || isFull
                      ? null
                      : () {
                          setState(() => selectedTime = time);
                          Navigator.pop(ctx);
                        },
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void submit(List<FirestoreOrder> pickupOrders) {
    final nameSection = _customerNameKey.currentState;
    final guestName = nameSection?.validateAndGetGuestName();
    if (guestName == null || guestName.isEmpty || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: Text(
            guestName == null || guestName.isEmpty
                ? (OrderCheckoutContext.instance.isKasirOrder
                    ? 'Masukkan nama pelanggan.'
                    : 'Nama pelanggan tidak ditemukan.')
                : 'Pilih jam pengambilan.',
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );
      return;
    }
    final name =
        OrderCheckoutContext.instance.customerNameForDatabase(guestName);

    if (OrderScheduleUtils.isTimeSlotPast(selectedTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Jam pengambilan sudah lewat.',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    final scheduled = OrderScheduleUtils.dateTimeFromTimeOfDay(selectedTime!);
    final label = OrderScheduleUtils.formatTimeOfDay(selectedTime!);

    try {
      PickupCapacityService.ensureAvailable(
        orders: pickupOrders,
        scheduledAt: scheduled,
      );
    } on PickupCapacityException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: Text(
            e.message,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );
      return;
    }

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Keranjang kosong. Pilih menu terlebih dahulu.',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    OrderCheckoutContext.instance.setPendingCheckout(
      PendingCheckout(
        orderType: 'pickup',
        customerName: name,
        customerEmail: nameSection?.customerEmail,
        scheduledAt: scheduled,
        scheduledTimeLabel: label,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = cart.totalPrice;

    return CustomerOrderNotificationScope(
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Pesanan ambil'),
      body: StreamBuilder<List<FirestoreOrder>>(
        stream: OrderService.streamOrders(orderType: 'pickup'),
        builder: (context, snapshot) {
          final pickupOrders = snapshot.data ?? [];
          final snap = PickupCapacityService.snapshot(pickupOrders);
          final selectedSlot = selectedTime == null
              ? null
              : snap.forTimeOfDay(selectedTime!);
          final isSelectedSlotFull = selectedSlot?.isFull ?? false;
          final canPay = _canProceedToPayment(pickupOrders);

          return MangkokUi.bodyGradient(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          MangkokBrandColors.orange,
                          MangkokBrandColors.orangeDeep,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color:
                              MangkokBrandColors.orange.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_bag_rounded,
                            color: MangkokBrandColors.cream, size: 30),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Pesanan ambil',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: MangkokBrandColors.cream,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          PriceFormat.rupiah(total),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: MangkokBrandColors.cream,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PickupCapacityOverview(
                  orders: pickupOrders,
                  focusedTime: selectedTime,
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: MangkokBrandColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: MangkokBrandColors.orange.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      children: [
                        CheckoutCustomerNameSection(
                          key: _customerNameKey,
                          onReady: () {
                            if (mounted) setState(() {});
                          },
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () => pickTime(pickupOrders),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: MangkokBrandColors.cream
                                    .withValues(alpha: 0.2),
                              ),
                              color:
                                  MangkokBrandColors.black.withValues(alpha: 0.35),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.75),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    selectedTime == null
                                        ? 'Pilih jam pengambilan'
                                        : selectedTime!.format(context),
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: selectedTime == null
                                          ? MangkokBrandColors.cream
                                              .withValues(alpha: 0.45)
                                          : MangkokBrandColors.cream,
                                    ),
                                  ),
                                ),
                                if (selectedTime != null)
                                  Builder(
                                    builder: (context) {
                                      final slot =
                                          snap.forTimeOfDay(selectedTime!);
                                      if (slot.isFull) {
                                        return const Text(
                                          'Penuh',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: MangkokBrandColors.orange,
                                          ),
                                        );
                                      }
                                      return Text(
                                        '${slot.remaining} tersisa',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 11,
                                          color: MangkokBrandColors.greenHerb
                                              .withValues(alpha: 0.9),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  decoration: BoxDecoration(
                    color: MangkokBrandColors.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border(
                      top: BorderSide(
                        color: MangkokBrandColors.orange.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Total pembayaran',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color:
                                  MangkokBrandColors.cream.withValues(alpha: 0.75),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            PriceFormat.rupiah(total),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: MangkokBrandColors.yellow,
                            ),
                          ),
                        ],
                      ),
                      if (isSelectedSlotFull) ...[
                        Text(
                          'Slot ${selectedSlot!.label} sudah penuh '
                          '(${PickupSlotConfig.maxOrdersPerHour} pesanan). '
                          'Pilih jam lain.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            height: 1.35,
                            color: MangkokBrandColors.orange
                                .withValues(alpha: 0.95),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: MangkokGradientButton(
                          label: 'Lanjut pembayaran',
                          onPressed:
                              canPay ? () => submit(pickupOrders) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
    );
  }
}
