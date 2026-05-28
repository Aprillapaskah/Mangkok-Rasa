import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Profil singkat pelanggan login.
class CustomerProfile {
  const CustomerProfile({
    required this.displayName,
    this.email,
  });

  final String displayName;
  final String? email;
}

/// Profil pelanggan yang sedang login (koleksi `users`).
abstract final class CustomerProfileService {
  static Future<CustomerProfile?> fetchProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    String? displayName;
    String? email = user.email;

    if (doc.exists) {
      final data = doc.data();
      if (data != null) {
        final dn = data['displayName']?.toString().trim();
        if (dn != null && dn.isNotEmpty) displayName = dn;

        final em = data['email']?.toString().trim();
        if (em != null && em.isNotEmpty) email = em;

        displayName ??= data['username']?.toString().trim();
      }
    }

    displayName ??= user.displayName ?? email ?? 'Pelanggan';

    return CustomerProfile(displayName: displayName, email: email);
  }

  static Future<String?> fetchDisplayName() async {
    final profile = await fetchProfile();
    return profile?.displayName;
  }
}
