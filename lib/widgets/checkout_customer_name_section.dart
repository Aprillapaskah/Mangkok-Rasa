import 'package:flutter/material.dart';

import '../mangkok_brand_colors.dart';
import '../mangkok_ui.dart';
import '../services/customer_profile_service.dart';
import '../services/order_checkout_context.dart';

/// Nama pemesan: otomatis (pelanggan) atau input (kasir).
class CheckoutCustomerNameSection extends StatefulWidget {
  const CheckoutCustomerNameSection({super.key, this.onReady});

  final VoidCallback? onReady;

  @override
  State<CheckoutCustomerNameSection> createState() =>
      CheckoutCustomerNameSectionState();
}

class CheckoutCustomerNameSectionState
    extends State<CheckoutCustomerNameSection> {
  final _guestNameCtrl = TextEditingController();
  CustomerProfile? _profile;
  bool _loading = true;

  bool get _isKasir => OrderCheckoutContext.instance.isKasirOrder;

  bool get isReady => _isKasir || !_loading;

  @override
  void initState() {
    super.initState();
    if (_isKasir) {
      _loading = false;
    } else {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    final profile = await CustomerProfileService.fetchProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
    widget.onReady?.call();
  }

  @override
  void dispose() {
    _guestNameCtrl.dispose();
    super.dispose();
  }

  /// Nama tamu untuk validasi & simpan (belum diformat kasir).
  String? validateAndGetGuestName() {
    if (_isKasir) {
      final name = _guestNameCtrl.text.trim();
      if (name.isEmpty) return null;
      return name;
    }
    final name = _profile?.displayName.trim() ?? '';
    if (name.isEmpty) return null;
    return name;
  }

  String? get customerEmail =>
      _isKasir ? null : _profile?.email;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: MangkokBrandColors.orange,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Memuat data...',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream,
              ),
            ),
          ],
        ),
      );
    }

    if (_isKasir) {
      final kasir = OrderCheckoutContext.instance.kasirStaffName ?? 'Kasir';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.point_of_sale_rounded,
                size: 18,
                color: MangkokBrandColors.orange.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kasir: $kasir',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: MangkokBrandColors.cream.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _guestNameCtrl,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
            cursorColor: MangkokBrandColors.orange,
            decoration: MangkokUi.textFieldDecoration(
              hintText: 'Nama pelanggan',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: MangkokBrandColors.cream,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tersimpan sebagai: $kasir - [nama pelanggan]',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(
          Icons.person_outline_rounded,
          color: MangkokBrandColors.cream.withValues(alpha: 0.7),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nama pemesan',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _profile?.displayName ?? '-',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: MangkokBrandColors.cream,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.verified_user_outlined,
          size: 18,
          color: MangkokBrandColors.greenHerb.withValues(alpha: 0.85),
        ),
      ],
    );
  }
}
