import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'services/auth_service.dart';
import 'user_role.dart';

class KasirKaryawanDetailPage extends StatefulWidget {
  const KasirKaryawanDetailPage({
    super.key,
    required this.staff,
  });

  final Map<String, dynamic> staff;

  @override
  State<KasirKaryawanDetailPage> createState() =>
      _KasirKaryawanDetailPageState();
}

class _KasirKaryawanDetailPageState extends State<KasirKaryawanDetailPage> {
  final _auth = AuthService();
  late String _selectedRoleUi;
  bool _busy = false;

  static const _roleOptions = ['Pelanggan', 'Koki', 'Kasir'];

  @override
  void initState() {
    super.initState();
    _selectedRoleUi = UserRole.label(widget.staff['role'] as String? ?? '');
    if (!_roleOptions.contains(_selectedRoleUi)) {
      _selectedRoleUi = 'Pelanggan';
    }
  }

  Future<void> _saveRole() async {
    final role = UserRole.fromUiLabel(_selectedRoleUi);
    if (role == null) return;

    setState(() => _busy = true);
    try {
      await _auth.updateStaffRole(
        uid: widget.staff['id'] as String,
        role: role,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      _snack('Peran diperbarui.');
    } on AuthException catch (e) {
      _snack(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MangkokBrandColors.card,
        title: const Text(
          'Hapus karyawan?',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream,
          ),
        ),
        content: Text(
          'Data ${widget.staff['displayName']} akan dihapus dari Firestore '
          '(profil + username).\n\n'
          'Akun di Authentication → Users perlu dihapus manual di Firebase Console '
          'jika ingin email tersebut bisa dipakai lagi.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(fontFamily: 'Poppins')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Hapus',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.red.shade400,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _auth.deleteStaffProfile(
        uid: widget.staff['id'] as String,
        username: widget.staff['username'] as String?,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      _snack(
        'Data Firestore dihapus. Hapus juga user di Firebase Console → Authentication jika perlu.',
      );
    } on AuthException catch (e) {
      _snack(e.message, isError: true);
    } on FirebaseException catch (e) {
      _snack(
        e.code == 'permission-denied'
            ? 'Akses ditolak. Jalankan: firebase deploy --only firestore:rules'
            : 'Gagal menghapus: ${e.message}',
        isError: true,
      );
    } catch (e) {
      _snack('Gagal menghapus: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor:
            isError ? Colors.red.shade800 : MangkokBrandColors.orangeDeep,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.staff['displayName'] as String;
    final email = widget.staff['email'] as String;
    final username = widget.staff['username'] as String;

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Detail karyawan'),
      body: MangkokUi.bodyGradient(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _infoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(Icons.alternate_email_rounded, '@$username'),
                  if (email.isNotEmpty)
                    _infoRow(Icons.email_outlined, email),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Posisi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: MangkokBrandColors.cream,
              ),
            ),
            const SizedBox(height: 10),
            ..._roleOptions.map(_roleChip),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: MangkokGradientButton(
                label: _busy ? 'Menyimpan...' : 'Simpan peran',
                onPressed: _busy ? null : _saveRole,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text(
                  'Hapus data karyawan',
                  style: TextStyle(fontFamily: 'Poppins'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade400,
                  side: BorderSide(color: Colors.red.shade400.withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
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

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: MangkokBrandColors.cream.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: MangkokBrandColors.cream.withValues(alpha: 0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleChip(String label) {
    final selected = _selectedRoleUi == label;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: MangkokBrandColors.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: _busy ? null : () => setState(() => _selectedRoleUi = label),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? MangkokBrandColors.orange
                    : MangkokBrandColors.cream.withValues(alpha: 0.12),
                width: selected ? 1.5 : 1,
              ),
              gradient: selected
                  ? LinearGradient(
                      colors: [
                        MangkokBrandColors.orange.withValues(alpha: 0.25),
                        Colors.transparent,
                      ],
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  _roleIcon(label),
                  color: selected
                      ? MangkokBrandColors.orange
                      : MangkokBrandColors.cream.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: MangkokBrandColors.orange,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _roleIcon(String label) {
    switch (label) {
      case 'Koki':
        return Icons.restaurant_rounded;
      case 'Kasir':
        return Icons.point_of_sale_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }
}
