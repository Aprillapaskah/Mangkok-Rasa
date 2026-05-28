import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../user_role.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  static String normalizeUsername(String username) =>
      username.trim().toLowerCase();

  Future<void> signInWithUsername({
    required String username,
    required String password,
    required String expectedRole,
  }) async {
    final normalized = normalizeUsername(username);
    if (normalized.isEmpty) {
      throw AuthException('Masukkan nama pengguna.');
    }
    if (password.isEmpty) {
      throw AuthException('Masukkan kata sandi.');
    }

    final usernameDoc =
        await _firestore.collection('usernames').doc(normalized).get();

    if (!usernameDoc.exists) {
      throw AuthException(
        'Nama pengguna tidak ditemukan. '
        'Pastikan dokumen usernames/$normalized sudah dibuat di Firestore.',
      );
    }

    final data = usernameDoc.data()!;
    final email = data['email'] as String?;
    final uid = data['uid'] as String?;

    if (email == null || email.isEmpty || uid == null) {
      throw AuthException('Data akun tidak lengkap. Hubungi admin.');
    }

    final UserCredential credential;
    try {
      credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(authErrorMessage(e));
    }

    // Harus pakai UID dari Auth — aturan Firestore: hanya boleh baca users/{uid} sendiri
    final authUid = credential.user!.uid;

    if (uid != authUid) {
      await _auth.signOut();
      throw AuthException(
        'Field uid di usernames/$normalized salah.\n'
        'Ganti menjadi: $authUid\n'
        '(salin dari Authentication → Users → User UID)',
      );
    }

    DocumentSnapshot<Map<String, dynamic>> userDoc;
    try {
      userDoc =
          await _firestore.collection('users').doc(authUid).get();
    } on FirebaseException catch (e) {
      await _auth.signOut();
      if (e.code == 'permission-denied') {
        throw AuthException(
          'Akses profil ditolak. Jalankan: firebase deploy --only firestore:rules',
        );
      }
      rethrow;
    }

    if (!userDoc.exists) {
      await _auth.signOut();
      throw AuthException(
        'Dokumen users/$authUid tidak ada. '
        'Buat dokumen dengan ID = User UID dari Authentication.',
      );
    }

    final role = userDoc.data()?['role'] as String?;
    if (role != expectedRole) {
      await _auth.signOut();
      throw AuthException(
        'Akun ini bukan ${UserRole.label(expectedRole)}. '
        'Pilih peran yang sesuai di halaman masuk.',
      );
    }
  }

  Future<void> register({
    required String email,
    required String username,
    required String password,
    String role = UserRole.customer,
    String? displayName,
  }) async {
    final trimmedEmail = email.trim();
    final normalized = normalizeUsername(username);

    if (trimmedEmail.isEmpty) {
      throw AuthException('Masukkan alamat email.');
    }
    if (normalized.isEmpty) {
      throw AuthException('Masukkan nama pengguna.');
    }
    if (password.length < 6) {
      throw AuthException('Kata sandi minimal 6 karakter.');
    }

    final usernameTaken =
        await _firestore.collection('usernames').doc(normalized).get();
    if (usernameTaken.exists) {
      throw AuthException('Nama pengguna sudah dipakai.');
    }

    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(authErrorMessage(e));
    }

    final uid = credential.user!.uid;

    try {
      await _firestore.runTransaction((transaction) async {
        final usernameRef = _firestore.collection('usernames').doc(normalized);
        final userRef = _firestore.collection('users').doc(uid);

        transaction.set(usernameRef, {
          'uid': uid,
          'email': trimmedEmail,
        });
        transaction.set(userRef, {
          'email': trimmedEmail,
          'username': username.trim(),
          'usernameLower': normalized,
          'role': role,
          if (displayName != null && displayName.trim().isNotEmpty)
            'displayName': displayName.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      await credential.user?.delete();
      debugPrint('Register Firestore error: $e');
      throw AuthException('Gagal menyimpan profil. Coba lagi.');
    }
  }

  /// Kasir membuat akun karyawan (kasir/koki/pelanggan) tanpa logout.
  /// Otomatis: Authentication + users + usernames.
  Future<String> createStaffAccount({
    required String email,
    required String username,
    required String password,
    required String role,
    String? displayName,
    String? phone,
  }) async {
    await _ensureCurrentUserIsKasir();

    final trimmedEmail = email.trim();
    final normalized = normalizeUsername(username);

    if (trimmedEmail.isEmpty) {
      throw AuthException('Masukkan alamat email.');
    }
    if (normalized.isEmpty) {
      throw AuthException('Masukkan nama pengguna.');
    }
    if (password.length < 6) {
      throw AuthException('Kata sandi minimal 6 karakter.');
    }
    if (role != UserRole.kasir &&
        role != UserRole.chef &&
        role != UserRole.customer) {
      throw AuthException('Peran tidak valid.');
    }

    final usernameTaken =
        await _firestore.collection('usernames').doc(normalized).get();
    if (usernameTaken.exists) {
      throw AuthException('Nama pengguna sudah dipakai.');
    }

    FirebaseApp? secondaryApp;
    UserCredential? credential;

    try {
      final appName = 'StaffReg_${DateTime.now().millisecondsSinceEpoch}';
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final newUid = credential.user!.uid;

      try {
        await _firestore.runTransaction((transaction) async {
          final usernameRef =
              _firestore.collection('usernames').doc(normalized);
          final userRef = _firestore.collection('users').doc(newUid);

          transaction.set(usernameRef, {
            'uid': newUid,
            'email': trimmedEmail,
          });
          transaction.set(userRef, {
            'email': trimmedEmail,
            'username': username.trim(),
            'usernameLower': normalized,
            'role': role,
            if (displayName != null && displayName.trim().isNotEmpty)
              'displayName': displayName.trim(),
            if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
            'createdAt': FieldValue.serverTimestamp(),
            'createdBy': _auth.currentUser!.uid,
          });
        });
      } catch (e) {
        await credential.user?.delete();
        debugPrint('createStaffAccount Firestore error: $e');
        throw AuthException('Gagal menyimpan profil karyawan.');
      }

      return normalized;
    } on FirebaseAuthException catch (e) {
      throw AuthException(authErrorMessage(e));
    } finally {
      if (secondaryApp != null) {
        try {
          await FirebaseAuth.instanceFor(app: secondaryApp).signOut();
        } catch (_) {}
        await secondaryApp.delete();
      }
    }
  }

  Future<void> _ensureCurrentUserIsKasir() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw AuthException('Anda harus login sebagai kasir.');
    }

    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.data()?['role'] != UserRole.kasir) {
      throw AuthException('Hanya kasir yang dapat menambah akun karyawan.');
    }
  }

  Future<void> updateStaffRole({
    required String uid,
    required String role,
  }) async {
    await _ensureCurrentUserIsKasir();

    if (role != UserRole.kasir &&
        role != UserRole.chef &&
        role != UserRole.customer) {
      throw AuthException('Peran tidak valid.');
    }

    final currentUid = _auth.currentUser?.uid;
    if (currentUid == uid) {
      throw AuthException('Tidak dapat mengubah peran akun sendiri.');
    }

    await _firestore.collection('users').doc(uid).update({'role': role});
  }

  /// Hapus dokumen `users` + `usernames` di Firestore.
  ///
  /// Catatan: akun di Firebase Authentication tidak terhapus otomatis
  /// (butuh Admin SDK / konsol Firebase). Login dengan username lama akan gagal
  /// setelah dokumen `usernames` dihapus.
  Future<void> deleteStaffProfile({
    required String uid,
    String? username,
  }) async {
    await _ensureCurrentUserIsKasir();

    final currentUid = _auth.currentUser?.uid;
    if (currentUid == uid) {
      throw AuthException('Tidak dapat menghapus akun sendiri.');
    }

    final userRef = _firestore.collection('users').doc(uid);
    final userSnap = await userRef.get();
    if (!userSnap.exists) {
      throw AuthException('Data karyawan tidak ditemukan.');
    }

    final usernameRefs = <DocumentReference<Map<String, dynamic>>>{};

    final normalized = username != null && username.trim().isNotEmpty
        ? normalizeUsername(username)
        : normalizeUsername(
            userSnap.data()?['username']?.toString() ?? '',
          );

    if (normalized.isNotEmpty) {
      usernameRefs.add(_firestore.collection('usernames').doc(normalized));
    }

    final byUid = await _firestore
        .collection('usernames')
        .where('uid', isEqualTo: uid)
        .get();
    for (final doc in byUid.docs) {
      usernameRefs.add(doc.reference);
    }

    try {
      final batch = _firestore.batch();
      batch.delete(userRef);
      for (final ref in usernameRefs) {
        batch.delete(ref);
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw AuthException(
          'Akses ditolak. Deploy aturan Firestore terbaru:\n'
          'firebase deploy --only firestore:rules',
        );
      }
      throw AuthException('Gagal menghapus dari database: ${e.message}');
    }
  }

  Stream<List<Map<String, dynamic>>> streamStaffProfiles() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final username = data['username']?.toString() ?? '';
        return {
          'id': doc.id,
          'displayName': data['displayName'] ??
              (username.isNotEmpty ? username : '-'),
          'username': username,
          'usernameLower':
              data['usernameLower']?.toString() ?? normalizeUsername(username),
          'role': data['role'] ?? '',
          'email': data['email'] ?? '',
        };
      }).toList()
        ..sort((a, b) => (a['displayName'] as String)
            .toLowerCase()
            .compareTo((b['displayName'] as String).toLowerCase()));
    });
  }

  /// Login langsung dengan email + password (tanpa lookup username).
  /// Dipakai oleh LoginAsPage yang sudah mengambil email dari koleksi usernames.
  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(authErrorMessage(e));
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<String?> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return doc.data()?['role'] as String?;
  }

  static String authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Nama pengguna atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi gagal. Periksa internet Anda.';
      default:
        return 'Autentikasi gagal. Coba lagi.';
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
