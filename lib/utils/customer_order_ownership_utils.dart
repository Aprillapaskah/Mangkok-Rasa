import 'package:firebase_auth/firebase_auth.dart';

import '../models/firestore_order.dart';
import '../services/customer_profile_service.dart';

/// Cocokkan pesanan Firestore dengan pelanggan yang sedang login.
abstract final class CustomerOrderOwnershipUtils {
  static bool belongsToUser(FirestoreOrder order, User user) {
    return belongsToProfile(order, user, null);
  }

  static bool belongsToProfile(
    FirestoreOrder order,
    User user,
    CustomerProfile? profile,
  ) {
    final orderEmail = order.customerEmail.trim().toLowerCase();
    if (orderEmail.isNotEmpty) {
      final emails = <String>{
        if (user.email?.trim().isNotEmpty == true)
          user.email!.trim().toLowerCase(),
        if (profile?.email?.trim().isNotEmpty == true)
          profile!.email!.trim().toLowerCase(),
      };
      if (emails.contains(orderEmail)) return true;
    }

    final orderName = order.customerName.trim().toLowerCase();
    if (orderName.isEmpty) return false;

    final names = <String>{
      if (profile != null && profile.displayName.trim().isNotEmpty)
        profile.displayName.trim().toLowerCase(),
      if (user.displayName?.trim().isNotEmpty == true)
        user.displayName!.trim().toLowerCase(),
    };

    for (final name in names) {
      if (orderName == name) return true;
    }

    return false;
  }

  static bool belongsToCurrentUser(FirestoreOrder order) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return belongsToUser(order, user);
  }

  static List<FirestoreOrder> filterForUser(
    List<FirestoreOrder> orders,
    User user,
    CustomerProfile? profile,
  ) {
    return orders
        .where((order) => belongsToProfile(order, user, profile))
        .toList();
  }
}
