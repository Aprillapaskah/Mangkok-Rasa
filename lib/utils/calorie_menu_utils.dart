import '../cart_controller.dart';
import '../menu_model.dart';

/// Utilitas filter menu rekomendasi berdasarkan kalori.
abstract final class CalorieMenuUtils {
  static bool isDrinkGroup(String grupMenu) {
    final g = grupMenu.trim().toLowerCase();
    return g.contains('minuman') ||
        g.contains('drink') ||
        g.contains('beverage') ||
        g.contains('minum');
  }

  static double perMealKalori(double dailyKalori) => dailyKalori / 3;

  /// Total kalori isi keranjang (kalori menu × qty).
  static int totalCartKalori(List<CartItem> items) {
    var total = 0;
    for (final item in items) {
      if (item.menu.kalori > 0) {
        total += item.menu.kalori * item.qty;
      }
    }
    return total;
  }

  static bool cartExceedsPerMeal(
    List<CartItem> items,
    double dailyKalori,
  ) {
    final limit = perMealKalori(dailyKalori);
    return totalCartKalori(items) > limit.ceil();
  }

  static List<MenuItemModel> recommendedFood(
    List<MenuItemModel> menus,
    double dailyKalori,
  ) {
    final limit = perMealKalori(dailyKalori);
    return menus.where((m) {
      if (m.aktif == false) return false;
      if (isDrinkGroup(m.grupMenu)) return false;
      if (m.kalori <= 0) return false;
      return m.kalori <= limit; //Fungsi Kelayakan
    }).toList()
      ..sort((a, b) => b.kalori.compareTo(a.kalori)); //Pengurutan Menu
  }

  static List<MenuItemModel> recommendedDrinks(
    List<MenuItemModel> menus,
    double dailyKalori,
  ) {
    final limit = perMealKalori(dailyKalori);
    return menus.where((m) {
      if (m.aktif == false) return false;
      if (!isDrinkGroup(m.grupMenu)) return false;
      if (m.kalori <= 0) return true;
      return m.kalori <= limit;
    }).toList()
      ..sort((a, b) => a.kalori.compareTo(b.kalori));
  }
}
