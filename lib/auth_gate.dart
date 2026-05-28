import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';
import 'role_redirect_page.dart';
import 'mangkok_ui.dart';
import 'services/store_status_service.dart';
import 'store_status_scope.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: StoreStatusService.streamIsOpen(),
      builder: (context, storeSnapshot) {
        final isOpen = storeSnapshot.data ?? StoreStatusService.cachedIsOpen;

        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting ||
                (storeSnapshot.connectionState == ConnectionState.waiting &&
                    !storeSnapshot.hasData)) {
              return MangkokUi.loadingScaffold();
            }

            final child = !authSnapshot.hasData
                ? const LoginAsPage()
                : const RoleRedirectPage();

            return StoreStatusScope(isOpen: isOpen, child: child);
          },
        );
      },
    );
  }
}
