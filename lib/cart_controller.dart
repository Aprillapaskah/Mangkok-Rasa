import 'package:flutter/material.dart';
import 'menu_model.dart';

/// =======================
/// MODEL ITEM CART
/// =======================
class CartItem {
  final MenuItemModel menu;
  int qty;
  final List<String> varian;
  final int varianHarga;

  CartItem({
    required this.menu,
    required this.qty,
    required this.varian,
    required this.varianHarga,
  });

  int get totalPrice => (menu.price + varianHarga) * qty;
}

/// =======================
/// CART CONTROLLER
/// =======================
class CartController extends ChangeNotifier {
  /// singleton
  static final CartController instance = CartController._internal();

  CartController._internal();

  /// list item cart
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  /// =======================
  /// TOTAL HARGA
  /// =======================
  int get totalPrice {
    int total = 0;

    for (var item in _items) {
      total += item.totalPrice;
    }

    return total;
  }

  /// =======================
  /// TOTAL ITEM DI CART
  /// =======================
  int get totalKalori {
    var total = 0;
    for (final item in _items) {
      if (item.menu.kalori > 0) {
        total += item.menu.kalori * item.qty;
      }
    }
    return total;
  }

  int get totalItem {
    int total = 0;

    for (var item in _items) {
      total += item.qty;
    }

    return total;
  }

  /// =======================
  /// JUMLAH QTY PER MENU
  /// =======================
  int getQty(String menuId) {
    int total = 0;

    for (var item in _items) {
      if (item.menu.id == menuId) {
        total += item.qty;
      }
    }

    return total;
  }

  /// =======================
  /// TAMBAH ITEM
  /// =======================
  void addItem(
      MenuItemModel menu, int qty, List<String> varian, int varianHarga) {
    try {
      /// cek apakah menu sudah ada
      final index = _items.indexWhere((item) =>
          item.menu.id == menu.id && item.varian.join(",") == varian.join(","));

      if (index >= 0) {
        /// jika sudah ada → tambah qty
        _items[index].qty += qty;
      } else {
        /// jika belum ada → tambah item baru
        _items.add(
          CartItem(
            menu: menu,
            qty: qty,
            varian: varian,
            varianHarga: varianHarga,
          ),
        );
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Keranjang: $e');
    }
  }

  /// =======================
  /// KURANGI QTY 1 (per menu, baris terakhir di keranjang)
  /// =======================
  void decrementQty(String menuId) {
    for (var i = _items.length - 1; i >= 0; i--) {
      if (_items[i].menu.id == menuId) {
        if (_items[i].qty > 1) {
          _items[i].qty -= 1;
        } else {
          _items.removeAt(i);
        }
        notifyListeners();
        return;
      }
    }
  }

  /// =======================
  /// HAPUS SEMUA BARIS MENU ID INI
  /// =======================
  void removeItem(String menuId) {
    _items.removeWhere(
      (item) => item.menu.id == menuId,
    );

    notifyListeners();
  }

  /// =======================
  /// KOSONGKAN CART
  /// =======================
  void clearCart() {
    _items.clear();

    notifyListeners();
  }
}
