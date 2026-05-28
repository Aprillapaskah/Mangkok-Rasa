import 'package:flutter/material.dart';

/// Menyediakan [isOpen] dari Firestore ke subtree (di bawah [AuthGate]).
class StoreStatusScope extends InheritedWidget {
  const StoreStatusScope({
    super.key,
    required this.isOpen,
    required super.child,
  });

  final bool isOpen;

  static bool isOpenOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<StoreStatusScope>();
    return scope?.isOpen ?? true;
  }

  @override
  bool updateShouldNotify(StoreStatusScope oldWidget) =>
      oldWidget.isOpen != isOpen;
}
