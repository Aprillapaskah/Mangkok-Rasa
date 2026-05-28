// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'cart_controller.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'payment_page.dart';
import 'price_format.dart';
import 'models/pending_checkout.dart';
import 'services/order_checkout_context.dart';
import 'utils/order_schedule_utils.dart';
import 'widgets/checkout_customer_name_section.dart';

class ReservePage extends StatefulWidget {
  const ReservePage({super.key});

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  static const _places = [
    _PlaceOption('Lesehan atas', Icons.grid_view_rounded),
    _PlaceOption('Lesehan bawah', Icons.star_rounded),
    _PlaceOption('Kursi', Icons.chair_rounded),
  ];

  int jumlahOrang = 2;
  String selectedTempat = '';
  TimeOfDay? selectedTime;

  final _customerNameKey = GlobalKey<CheckoutCustomerNameSectionState>();

  bool get _nameSectionReady =>
      OrderCheckoutContext.instance.isKasirOrder ||
      (_customerNameKey.currentState?.isReady ?? false);

  List<TimeOfDay> get _availableTimes {
    final times = <TimeOfDay>[];
    for (int hour = 10; hour <= 19; hour++) {
      for (final minute in [0, 30]) {
        if (hour == 19 && minute > 0) continue;
        times.add(TimeOfDay(hour: hour, minute: minute));
      }
    }
    return times;
  }

  void _pickTime() {
    showModalBottomSheet(
      context: context,
      backgroundColor: MangkokBrandColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ListView(
          padding: const EdgeInsets.all(10),
          children: _availableTimes.map((time) {
            final isSelected = selectedTime?.hour == time.hour &&
                selectedTime?.minute == time.minute;
            final isPast = OrderScheduleUtils.isTimeSlotPast(time);

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: MangkokBrandColors.card,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  enabled: !isPast,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isPast
                          ? MangkokBrandColors.cream.withValues(alpha: 0.08)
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
                      color: isPast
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
                      : null,
                  trailing: isSelected && !isPast
                      ? const Icon(
                          Icons.check_rounded,
                          color: MangkokBrandColors.orange,
                        )
                      : null,
                  onTap: isPast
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

  void _submit() {
    final nameSection = _customerNameKey.currentState;
    final guestName = nameSection?.validateAndGetGuestName();
    if (guestName == null || guestName.isEmpty) {
      _snack(
        OrderCheckoutContext.instance.isKasirOrder
            ? 'Masukkan nama pelanggan.'
            : 'Nama pelanggan tidak ditemukan. Silakan login ulang.',
      );
      return;
    }
    final name = OrderCheckoutContext.instance
        .customerNameForDatabase(guestName);
    if (selectedTempat.isEmpty || selectedTime == null) {
      _snack('Lengkapi tempat duduk dan jam reservasi.');
      return;
    }
    if (OrderScheduleUtils.isTimeSlotPast(selectedTime!)) {
      _snack('Jam reservasi sudah lewat. Pilih jam yang masih tersedia.');
      return;
    }

    final cart = CartController.instance;
    if (cart.items.isEmpty) {
      _snack('Keranjang kosong. Pilih menu terlebih dahulu.');
      return;
    }

    final scheduled = OrderScheduleUtils.dateTimeFromTimeOfDay(selectedTime!);
    final label = OrderScheduleUtils.formatTimeOfDay(selectedTime!);

    OrderCheckoutContext.instance.setPendingCheckout(
      PendingCheckout(
        orderType: 'reservasi',
        customerName: name,
        customerEmail: nameSection?.customerEmail,
        scheduledAt: scheduled,
        scheduledTimeLabel: label,
        reservationSeats: jumlahOrang,
        reservationPlace: selectedTempat,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentPage()),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: MangkokBrandColors.card,
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = CartController.instance.totalPrice;

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Reservasi'),
      body: MangkokUi.bodyGradient(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _card(
              child: CheckoutCustomerNameSection(
                key: _customerNameKey,
                onReady: () {
                  if (mounted) setState(() {});
                },
              ),
            ),
            const SizedBox(height: 12),
            _card(child: _peopleRow()),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickTime,
              child: _card(child: _timeRow(context)),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      MangkokBrandColors.orange,
                      MangkokBrandColors.orangeDeep,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Total harga',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      PriceFormat.rupiah(total),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.yellow,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: _places
                    .map((p) => _placeTile(p.title, p.icon))
                    .toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: MangkokGradientButton(
                  label: 'Lanjut ke pembayaran',
                  onPressed: !_nameSectionReady ? null : _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _peopleRow() {
    return Row(
      children: [
        Icon(
          Icons.people_outline_rounded,
          color: MangkokBrandColors.cream.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Jumlah orang',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
        _qtyButton(Icons.remove_rounded, () {
          if (jumlahOrang > 1) setState(() => jumlahOrang--);
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '$jumlahOrang',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
        _qtyButton(Icons.add_rounded, () => setState(() => jumlahOrang++)),
      ],
    );
  }

  Widget _timeRow(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.access_time_rounded,
          color: MangkokBrandColors.cream.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            selectedTime == null
                ? 'Pilih jam reservasi'
                : selectedTime!.format(context),
            style: TextStyle(
              fontFamily: 'Poppins',
              color: selectedTime == null
                  ? MangkokBrandColors.cream.withValues(alpha: 0.45)
                  : MangkokBrandColors.cream,
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.22),
        ),
      ),
      child: child,
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: MangkokBrandColors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: MangkokBrandColors.cream),
        ),
      ),
    );
  }

  Widget _placeTile(String title, IconData icon) {
    final isSelected = selectedTempat == title;

    return GestureDetector(
      onTap: () => setState(() => selectedTempat = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? MangkokBrandColors.orange.withValues(alpha: 0.35)
              : MangkokBrandColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? MangkokBrandColors.orange
                : MangkokBrandColors.cream.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isSelected
                  ? MangkokBrandColors.cream
                  : MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: isSelected
                    ? MangkokBrandColors.cream
                    : MangkokBrandColors.cream.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceOption {
  const _PlaceOption(this.title, this.icon);
  final String title;
  final IconData icon;
}
