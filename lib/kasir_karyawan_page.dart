import 'package:flutter/material.dart';

import 'kasir_karyawan_detail_page.dart';
import 'kasir_tambah_karyawan.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/order_notification_event.dart';
import 'services/auth_service.dart';
import 'services/order_notification_hub.dart';
import 'user_role.dart';
import 'widgets/order_notification_listener.dart';

class KasirKaryawanPage extends StatefulWidget {
  const KasirKaryawanPage({super.key});

  @override
  State<KasirKaryawanPage> createState() => _KasirKaryawanPageState();
}

class _KasirKaryawanPageState extends State<KasirKaryawanPage> {
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    OrderNotificationHub.instance.ensureListening();
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.kasir,
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Karyawan'),
      body: MangkokUi.bodyGradient(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _auth.streamStaffProfiles(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Gagal memuat daftar karyawan.\n'
                    'Deploy aturan Firestore terbaru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: MangkokBrandColors.cream.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: MangkokBrandColors.orange,
                ),
              );
            }

            final staff = snapshot.data!;

            if (staff.isEmpty) {
              return _emptyState();
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: staff.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = staff[index];
                return _karyawanTile(item);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: MangkokBrandColors.orange,
        foregroundColor: MangkokBrandColors.cream,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => const KasirTambahKaryawanPage(),
            ),
          );
          if (created == true && mounted) setState(() {});
        },
      ),
    ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 80,
            color: MangkokBrandColors.cream.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 12),
          Text(
            'Karyawan belum ditambahkan',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              color: MangkokBrandColors.cream.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDetail(Map<String, dynamic> item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => KasirKaryawanDetailPage(staff: item),
      ),
    );
    if (changed == true && mounted) setState(() {});
  }

  Widget _karyawanTile(Map<String, dynamic> item) {
    final nama = item['displayName'] as String;
    final peran = UserRole.label(item['role'] as String);
    final username = item['username'] as String;
    final email = item['email'] as String;

    return Material(
      color: MangkokBrandColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openDetail(item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: MangkokBrandColors.orange.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    MangkokBrandColors.orange.withValues(alpha: 0.25),
                child: Text(
                  nama.isNotEmpty ? nama.substring(0, 1).toUpperCase() : '?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: MangkokBrandColors.cream,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$peran · @$username',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: MangkokBrandColors.cream.withValues(alpha: 0.4),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: MangkokBrandColors.cream.withValues(alpha: 0.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
