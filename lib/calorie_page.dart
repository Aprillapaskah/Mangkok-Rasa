import 'dart:ui';
import 'package:flutter/material.dart';
import 'cart_controller.dart';
import 'menu_calorie_page.dart';
import 'navigation/role_navigation.dart';
import 'services/order_checkout_context.dart';
import 'utils/calorie_menu_utils.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class CaloriePage extends StatefulWidget {
  const CaloriePage({super.key});

  @override
  State<CaloriePage> createState() => _CaloriePageState();
}

class _CaloriePageState extends State<CaloriePage> {
  final namaController = TextEditingController();
  final umurController = TextEditingController();
  final beratController = TextEditingController();
  final tinggiController = TextEditingController();

  String gender = 'Laki-laki';
  String aktivitas = 'Sangat Ringan';

  double? hasilKalori;
  String kategori = '';

  void _openMenu(BuildContext context, String orderType) {
    if (hasilKalori == null) return;

    CartController.instance.clearCart();
    OrderCheckoutContext.instance.beginCalorieCheckout(
      orderType,
      hasilKalori!,
    );

    Navigator.push(
      context,
      RoleNavigation.fadeRoute(
        MenuCaloriePage(
          targetKalori: hasilKalori!,
          orderType: orderType,
        ),
      ),
    );
  }

  void hitungKalori() {
    final umur = int.tryParse(umurController.text) ?? 0;
    final berat = double.tryParse(beratController.text) ?? 0;
    final tinggi = double.tryParse(tinggiController.text) ?? 0;

    if (umur == 0 || berat == 0 || tinggi == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: const Text(
            'Lengkapi semua data!',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );
      return;
    }

    double bmr;

    if (gender == 'Laki-laki') {
      bmr = (10 * berat) + (6.25 * tinggi) - (5 * umur) + 5;
    } else {
      bmr = (10 * berat) + (6.25 * tinggi) - (5 * umur) - 161;
    }

    double faktor = 1.3;

    if (aktivitas == 'Ringan') {
      faktor = (gender == 'Laki-laki') ? 1.56 : 1.55;
    } else if (aktivitas == 'Sedang') {
      faktor = (gender == 'Laki-laki') ? 1.76 : 1.7;
    } else if (aktivitas == 'Berat') {
      faktor = (gender == 'Laki-laki') ? 2.1 : 2.0;
    }

    final tdee = bmr * faktor;

    if (tdee < 1800) {
      kategori = 'Kebutuhan Rendah';
    } else if (tdee < 2500) {
      kategori = 'Kebutuhan Normal';
    } else {
      kategori = 'Kebutuhan Tinggi';
    }

    setState(() {
      hasilKalori = tdee;
    });
  }

  @override
  void dispose() {
    namaController.dispose();
    umurController.dispose();
    beratController.dispose();
    tinggiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/Background_Login.png',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  MangkokBrandColors.black.withValues(alpha: 0.82),
                  MangkokBrandColors.surface.withValues(alpha: 0.94),
                  MangkokBrandColors.black,
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: MangkokBrandColors.cream,
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                  const Text(
                    'Hitung kalori',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Estimasi kebutuhan harian Anda',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color:
                              MangkokBrandColors.card.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: MangkokBrandColors.orange
                                .withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          children: [
                            _inputField(
                              icon: Icons.person_outline_rounded,
                              hint: 'Nama',
                              controller: namaController,
                            ),
                            _inputField(
                              icon: Icons.cake_outlined,
                              hint: 'Umur',
                              controller: umurController,
                              keyboard: TextInputType.number,
                            ),
                            _dropdownField(
                              icon: Icons.wc_rounded,
                              value: gender,
                              items: const ['Laki-laki', 'Perempuan'],
                              onChanged: (v) => setState(() => gender = v),
                            ),
                            _inputField(
                              icon: Icons.monitor_weight_outlined,
                              hint: 'Berat (kg)',
                              controller: beratController,
                              keyboard: TextInputType.number,
                            ),
                            _inputField(
                              icon: Icons.height_rounded,
                              hint: 'Tinggi (cm)',
                              controller: tinggiController,
                              keyboard: TextInputType.number,
                            ),
                            _dropdownField(
                              icon: Icons.fitness_center_rounded,
                              value: aktivitas,
                              items: const [
                                'Sangat Ringan',
                                'Ringan',
                                'Sedang',
                                'Berat',
                              ],
                              onChanged: (v) => setState(() => aktivitas = v),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: MangkokGradientButton(
                                label: 'Hitung',
                                onPressed: hitungKalori,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (hasilKalori != null) ...[
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color:
                                MangkokBrandColors.card.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: MangkokBrandColors.orange
                                  .withValues(alpha: 0.28),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Kebutuhan kalori harian',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.7),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${hasilKalori!.toStringAsFixed(0)} kkal',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: MangkokBrandColors.yellow,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                kategori,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.65),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _CaloriePerMealSplit(dailyKalori: hasilKalori!),
                              const SizedBox(height: 22),
                              Text(
                                'Pilih layanan pesanan',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _CalorieServiceButton(
                                      icon: Icons.event_seat_rounded,
                                      label: 'Reservasi',
                                      onTap: () => _openMenu(
                                        context,
                                        'reservasi',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _CalorieServiceButton(
                                      icon: Icons.shopping_bag_rounded,
                                      label: 'Ambil di tempat',
                                      onTap: () => _openMenu(
                                        context,
                                        RoleNavigation.customerOrderType,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream,
          fontSize: 14,
        ),
        cursorColor: MangkokBrandColors.orange,
        decoration: MangkokUi.textFieldDecoration(
          hintText: hint,
          prefixIcon: Icon(
            icon,
            color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }

  Widget _dropdownField({
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey<String>(value),
        initialValue: value,
        dropdownColor: MangkokBrandColors.card,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: MangkokBrandColors.cream,
          fontSize: 14,
        ),
        decoration: MangkokUi.textFieldDecoration(
          prefixIcon: Icon(
            icon,
            color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          ),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e),
              ),
            )
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _CalorieServiceButton extends StatelessWidget {
  const _CalorieServiceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MangkokBrandColors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: MangkokBrandColors.orange, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MangkokBrandColors.cream,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaloriePerMealSplit extends StatelessWidget {
  const _CaloriePerMealSplit({required this.dailyKalori});

  final double dailyKalori;

  @override
  Widget build(BuildContext context) {
    final perMeal = CalorieMenuUtils.perMealKalori(dailyKalori);
    final slots = [
      (Icons.wb_twilight_rounded, 'Sarapan', MangkokBrandColors.orange),
      (Icons.wb_sunny_rounded, 'Makan siang', MangkokBrandColors.yellow),
      (Icons.nightlight_round, 'Makan malam', MangkokBrandColors.greenHerb),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pembagian 3 waktu makan',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: MangkokBrandColors.cream.withValues(alpha: 0.55),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(slots.length, (i) {
            final slot = slots[i];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < slots.length - 1 ? 8 : 0),
                child: _MealSlotCard(
                  icon: slot.$1,
                  label: slot.$2,
                  accent: slot.$3,
                  kalori: perMeal,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _MealSlotCard extends StatelessWidget {
  const _MealSlotCard({
    required this.icon,
    required this.label,
    required this.accent,
    required this.kalori,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final double kalori;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: MangkokBrandColors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: MangkokBrandColors.cream.withValues(alpha: 0.85),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            kalori.toStringAsFixed(0),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          Text(
            'kkal',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              color: MangkokBrandColors.cream.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
