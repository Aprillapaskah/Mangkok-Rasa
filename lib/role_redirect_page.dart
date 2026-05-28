import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'navigation/role_navigation.dart';
import 'services/auth_service.dart';
import 'services/store_status_service.dart';
import 'store_status_scope.dart';

class RoleRedirectPage extends StatelessWidget {
  const RoleRedirectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isOpen = StoreStatusScope.isOpenOf(context);

    if (user == null) {
      return const LoginAsPage();
    }

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MangkokUi.loadingScaffold();
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const _ProfileErrorView(
            message: 'Profil pengguna tidak ditemukan.',
          );
        }

        final role = snapshot.data!.data()?['role'] as String?;

        if (role == null || role.isEmpty) {
          return const _ProfileErrorView(
            message: 'Peran akun tidak dikenali.',
          );
        }

        if (!StoreStatusService.canLoginWithRole(role, isOpen)) {
          return _ForceSignOutView(role: role);
        }

        return RoleNavigation.homeForRole(role);
      },
    );
  }
}

/// Keluar otomatis jika restoran tutup dan bukan kasir.
class _ForceSignOutView extends StatefulWidget {
  const _ForceSignOutView({required this.role});

  final String role;

  @override
  State<_ForceSignOutView> createState() => _ForceSignOutViewState();
}

class _ForceSignOutViewState extends State<_ForceSignOutView> {
  @override
  void initState() {
    super.initState();
    _signOut();
  }

  Future<void> _signOut() async {
    await AuthService().signOut();
  }

  @override
  Widget build(BuildContext context) {
    return MangkokUi.loadingScaffold();
  }
}

class _ProfileErrorView extends StatelessWidget {
  const _ProfileErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      body: MangkokUi.bodyGradient(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: MangkokBrandColors.orange,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () async {
                    await AuthService().signOut();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: MangkokBrandColors.orange,
                    foregroundColor: MangkokBrandColors.cream,
                  ),
                  child: const Text(
                    'Keluar',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
