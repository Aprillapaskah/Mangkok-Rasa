// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'cart_controller.dart';
import 'invoice_page.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'price_format.dart';
import 'services/order_checkout_context.dart';
import 'services/payment_proof_service.dart';
import 'services/qris_download_service.dart';
import 'utils/payment_error_utils.dart';
import 'widgets/customer_order_notification_scope.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final checkout = OrderCheckoutContext.instance;
      if (!checkout.hasPendingCheckout || _cart.items.isEmpty) {
        _snack(
          'Data pesanan tidak lengkap. Ulangi dari keranjang.',
          isError: true,
        );
        Navigator.maybePop(context);
      }
    });
  }

  static const _methods = [
    _PayMethod('cash', 'Tunai', Icons.payments_rounded),
    _PayMethod('transfer', 'Transfer bank', Icons.account_balance_rounded),
    _PayMethod('qris', 'QRIS', Icons.qr_code_rounded),
  ];

  static const _bankAccounts = [
    _BankAccount(
      bank: 'BCA',
      holder: 'Anita Purnamasari',
      number: '0770853826',
    ),
    _BankAccount(
      bank: 'Mandiri',
      holder: 'Anita Purnamasari',
      number: '1380023661965',
    ),
  ];

  final _cart = CartController.instance;
  final _picker = ImagePicker();

  String _selectedMethod = 'cash';
  File? _proofFile;
  bool _qrisDownloaded = false;
  bool _busy = false;

  bool get _needsProof =>
      _selectedMethod == 'transfer' || _selectedMethod == 'qris';

  bool get _canPay {
    if (_busy) return false;
    if (!_needsProof) return true;
    if (_selectedMethod == 'qris' && !_qrisDownloaded) return false;
    return _proofFile != null;
  }

  String get _paymentLabel {
    return switch (_selectedMethod) {
      'cash' => 'Tunai',
      'transfer' => 'Transfer bank',
      'qris' => 'QRIS',
      _ => 'Tunai',
    };
  }

  Future<void> _pickProof() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _proofFile = File(picked.path));
  }

  Future<void> _downloadQris() async {
    setState(() => _busy = true);
    try {
      await QrisDownloadService.saveToGallery();
      if (!mounted) return;
      setState(() => _qrisDownloaded = true);
      _snack('QRIS disimpan ke galeri. Upload bukti setelah bayar.');
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal menyimpan QRIS: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handlePayment() async {
    if (!_canPay) {
      if (_needsProof && _proofFile == null) {
        _snack('Upload bukti transaksi terlebih dahulu.', isError: true);
      } else if (_selectedMethod == 'qris' && !_qrisDownloaded) {
        _snack('Unduh kode QRIS terlebih dahulu.', isError: true);
      }
      return;
    }

    setState(() => _busy = true);

    try {
      String? proofUrl;
      if (_needsProof && _proofFile != null) {
        proofUrl = await PaymentProofService.uploadProof(_proofFile!);
      }

      await PaymentProofService.submitPaidOrder(
        paymentMethod: _paymentLabel,
        proofUrl: proofUrl,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InvoicePage(
            paymentMethod: _paymentLabel,
            total: _cart.totalPrice,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _snack('Pembayaran gagal: ${PaymentErrorUtils.format(e)}', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyAccountNumber(String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!mounted) return;
    _snack('Nomor rekening disalin: $number');
  }

  void _snack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        backgroundColor:
            isError ? Colors.red.shade800 : MangkokBrandColors.orangeDeep,
      ),
    );
  }

  void _onMethodChanged(String value) {
    setState(() {
      _selectedMethod = value;
      if (value != 'qris') _qrisDownloaded = false;
      if (value == 'cash') _proofFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _cart.totalPrice;

    return CustomerOrderNotificationScope(
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Pembayaran'),
      body: MangkokUi.bodyGradient(
        child: Column(
          children: [
            _TotalBanner(total: total),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Text(
                    'Metode pembayaran',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._methods.map(
                    (m) => _MethodTile(
                      method: m,
                      groupValue: _selectedMethod,
                      onTap: () => _onMethodChanged(m.value),
                    ),
                  ),
                  if (_selectedMethod == 'transfer') ...[
                    const SizedBox(height: 16),
                    _BankAccountsSection(
                      accounts: _bankAccounts,
                      onCopy: _copyAccountNumber,
                    ),
                  ],
                  if (_selectedMethod == 'qris') ...[
                    const SizedBox(height: 16),
                    _QrisSection(
                      downloaded: _qrisDownloaded,
                      busy: _busy,
                      onDownload: _downloadQris,
                    ),
                  ],
                  if (_needsProof) ...[
                    const SizedBox(height: 16),
                    _ProofSection(
                      proofFile: _proofFile,
                      qrisMode: _selectedMethod == 'qris',
                      qrisReady: _qrisDownloaded,
                      onPick: _pickProof,
                    ),
                  ],
                  if (_selectedMethod == 'cash') ...[
                    const SizedBox(height: 12),
                    Text(
                      'Pembayaran tunai dilakukan di kasir saat pengambilan.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: MangkokGradientButton(
                  label: _busy ? 'Memproses...' : 'Bayar sekarang',
                  onPressed: _canPay ? _handlePayment : null,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _PayMethod {
  const _PayMethod(this.value, this.title, this.icon);
  final String value;
  final String title;
  final IconData icon;
}

class _BankAccount {
  const _BankAccount({
    required this.bank,
    required this.holder,
    required this.number,
  });

  final String bank;
  final String holder;
  final String number;
}

class _BankAccountsSection extends StatelessWidget {
  const _BankAccountsSection({
    required this.accounts,
    required this.onCopy,
  });

  final List<_BankAccount> accounts;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Rekening tujuan',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              color: MangkokBrandColors.cream,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Transfer ke salah satu rekening di bawah. Ketuk nomor rekening untuk menyalin.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              height: 1.4,
              color: MangkokBrandColors.cream.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 12),
          ...accounts.map((account) => _BankAccountTile(
                account: account,
                onCopy: () => onCopy(account.number),
              )),
        ],
      ),
    );
  }
}

class _BankAccountTile extends StatelessWidget {
  const _BankAccountTile({
    required this.account,
    required this.onCopy,
  });

  final _BankAccount account;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MangkokBrandColors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MangkokBrandColors.cream.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bank: ${account.bank}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: MangkokBrandColors.orange,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            account.holder,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: MangkokBrandColors.cream.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        account.number,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 0.5,
                          color: MangkokBrandColors.yellow,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: MangkokBrandColors.cream.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalBanner extends StatelessWidget {
  const _TotalBanner({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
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
            color: MangkokBrandColors.orange.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total tagihan',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            PriceFormat.rupiah(total),
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.yellow,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.groupValue,
    required this.onTap,
  });

  final _PayMethod method;
  final String groupValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = groupValue == method.value;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MangkokBrandColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? MangkokBrandColors.orange
                : MangkokBrandColors.cream.withValues(alpha: 0.15),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              method.icon,
              color: selected
                  ? MangkokBrandColors.orange
                  : MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method.title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  color: MangkokBrandColors.cream,
                ),
              ),
            ),
            Radio<String>(
              value: method.value,
              groupValue: groupValue,
              activeColor: MangkokBrandColors.orange,
              onChanged: (_) => onTap(),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrisSection extends StatelessWidget {
  const _QrisSection({
    required this.downloaded,
    required this.busy,
    required this.onDownload,
  });

  final bool downloaded;
  final bool busy;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              QrisDownloadService.assetPath,
              height: 200,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            downloaded
                ? 'QRIS sudah diunduh. Bayar lalu upload bukti di bawah.'
                : 'Unduh QRIS ke galeri, bayar via aplikasi bank/e-wallet, lalu upload bukti.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              height: 1.4,
              color: MangkokBrandColors.cream.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onDownload,
              icon: Icon(
                downloaded ? Icons.check_circle_outline : Icons.download_rounded,
                color: downloaded
                    ? MangkokBrandColors.greenHerb
                    : MangkokBrandColors.orange,
              ),
              label: Text(
                downloaded ? 'QRIS sudah diunduh' : 'Unduh QRIS',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: MangkokBrandColors.cream,
                side: BorderSide(
                  color: downloaded
                      ? MangkokBrandColors.greenHerb
                      : MangkokBrandColors.orange,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofSection extends StatelessWidget {
  const _ProofSection({
    required this.proofFile,
    required this.qrisMode,
    required this.qrisReady,
    required this.onPick,
  });

  final File? proofFile;
  final bool qrisMode;
  final bool qrisReady;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final canPick = !qrisMode || qrisReady;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bukti transaksi *',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              color: MangkokBrandColors.cream,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            qrisMode && !qrisReady
                ? 'Unduh QRIS terlebih dahulu sebelum upload bukti.'
                : 'Wajib diunggah sebelum pesanan dapat dibayar.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: MangkokBrandColors.cream.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 12),
          if (proofFile != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                proofFile!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: canPick ? onPick : null,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(
              proofFile == null ? 'Pilih foto bukti' : 'Ganti bukti',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: MangkokBrandColors.cream,
              side: BorderSide(
                color: MangkokBrandColors.orange.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
