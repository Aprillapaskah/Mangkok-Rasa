import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mangkok_rasa/category_model.dart';
import 'package:mangkok_rasa/category_service.dart';

import 'menu_service.dart';
import 'menu_model.dart';
import 'price_format.dart';
import 'grup_menu_service.dart';
import 'cart_controller.dart';
import 'floating_cart_bar.dart';
import 'customize_menu_page.dart';
import 'navigation/cart_guard.dart';
import 'mangkok_brand_colors.dart';
import 'widgets/menu_network_image.dart';
import 'services/order_checkout_context.dart';
import 'services/store_status_service.dart';
import 'services/customer_push_notification_service.dart';
import 'widgets/store_closed_view.dart';
import 'widgets/customer_order_notification_scope.dart';
import 'widgets/order_notification_listener.dart';
import 'models/order_notification_event.dart';

class MenuPage extends StatefulWidget {
  final double? targetKalori;
  final String orderType;

  const MenuPage({
    super.key,
    this.targetKalori,
    required this.orderType,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String selectedCategory = "";

  bool get _isLoggedIn => FirebaseAuth.instance.currentUser != null;

  @override
  void initState() {
    super.initState();
    if (_isLoggedIn && widget.orderType != 'kasir') {
      CustomerPushNotificationService.instance.activateForCustomer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final kasirMenu = widget.orderType == 'kasir';
    final kasirOrder = OrderCheckoutContext.instance.isKasirOrder;
    final isCustomerSession = _isLoggedIn && !kasirMenu && !kasirOrder;

    Widget content = StreamBuilder<bool>(
      stream: StoreStatusService.streamIsOpen(),
      builder: (context, storeSnap) {
        final isOpen = storeSnap.data ?? true;
        if (!isOpen && !kasirMenu && !kasirOrder) {
          return StoreClosedView(
            onBack: () => Navigator.maybePop(context),
          );
        }
        final scaffold = _buildMenuScaffold(context);

        if (kasirMenu || kasirOrder) {
          return OrderNotificationListener(
            audience: NotificationAudience.kasir,
            child: scaffold,
          );
        }

        return scaffold;
      },
    );

    if (isCustomerSession) {
      content = CustomerOrderNotificationScope(child: content);
    }

    return content;
  }

  Widget _buildMenuScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: AppBar(
        backgroundColor: MangkokBrandColors.surface.withValues(alpha: 0.94),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: MangkokBrandColors.cream,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          tooltip: _isLoggedIn ? 'Kembali ke layanan' : 'Kembali',
          onPressed: () => Navigator.maybePop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: MangkokBrandColors.orange.withValues(alpha: 0.12),
          ),
        ),
        title: Image.asset('assets/images/LogoGambar.png', height: 36),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              MangkokBrandColors.surface,
              MangkokBrandColors.black,
              MangkokBrandColors.black,
            ],
            stops: const [0, 0.32, 1],
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                StreamBuilder<List<String>>(
                  stream: GrupMenuService.streamGrupMenu(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Gagal memuat kategori menu.\n'
                          'Deploy aturan Firestore (firebase deploy --only firestore:rules).',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: MangkokBrandColors.cream.withValues(alpha: 0.8),
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: MangkokBrandColors.orange,
                        ),
                      );
                    }

                    final categories = snapshot.data!;
                    if (selectedCategory.isEmpty && categories.isNotEmpty) {
                      selectedCategory = categories.first;
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: categories.map((cat) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 14),
                              child: CategoryIcon(
                                title: cat,
                                active: selectedCategory == cat,
                                onTap: () {
                                  setState(() {
                                    selectedCategory = cat;
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: MangkokBrandColors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: MangkokBrandColors.orange
                              .withValues(alpha: 0.22),
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: MangkokBrandColors.orange.withValues(alpha: 0.06),
                          blurRadius: 28,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: StreamBuilder<List<MenuItemModel>>(
                      stream: MenuService.streamMenu(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Gagal memuat menu dari database.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.8),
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

                        final filteredMenu = snapshot.data!.where((menu) {
                          final sameCategory = menu.grupMenu == selectedCategory;

                          if (widget.targetKalori != null) {
                            return sameCategory &&
                                menu.kalori <= widget.targetKalori!;
                          }

                          return sameCategory;
                        }).toList();

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                          itemCount: filteredMenu.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            return MenuCard(
                              item: filteredMenu[index],
                              orderType: widget.orderType,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            FloatingCartBar(orderType: widget.orderType),
          ],
        ),
      ),
    );
  }
}

/// Ikon grup menu (pill / neon ring halus).
class CategoryIcon extends StatelessWidget {
  final String title;
  final bool active;
  final VoidCallback onTap;

  const CategoryIcon({
    super.key,
    required this.title,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: active
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        MangkokBrandColors.orange,
                        MangkokBrandColors.orangeDeep,
                      ],
                    )
                  : null,
              color: active ? null : MangkokBrandColors.card,
              border: Border.all(
                color: active
                    ? Colors.transparent
                    : MangkokBrandColors.cream.withValues(alpha: 0.22),
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: MangkokBrandColors.orange.withValues(alpha: 0.35),
                        blurRadius: 14,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              Icons.restaurant_rounded,
              color: active
                  ? MangkokBrandColors.cream
                  : MangkokBrandColors.cream.withValues(alpha: 0.55),
              size: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.15,
              color: active
                  ? MangkokBrandColors.cream
                  : MangkokBrandColors.cream.withValues(alpha: 0.65),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final MenuItemModel item;
  final String orderType;

  const MenuCard({
    super.key,
    required this.item,
    required this.orderType,
  });

  bool hasRequiredVariant(List<CategoryModel> categories, String menuId) {
    for (var cat in categories) {
      if (cat.menus.contains(menuId)) {
        if (cat.varianStatus.values.any((v) => v == true)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _hasVarian(MenuItemModel menu) {
    return menu.kategoriVarian.any((v) => v.trim().isNotEmpty && v != '_');
  }

  void _openCustomize(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomizeMenuPage(
          menu: item,
          orderType: orderType,
        ),
      ),
    );
  }

  void _onAddToCart(
    BuildContext context,
    CartController cart, {
    required bool wajib,
    required bool hasVarian,
  }) {
    if (wajib || hasVarian) {
      _openCustomize(context);
    } else {
      cart.addItem(item, 1, [], 0);
    }
  }

  Widget _pillActionButton({
    required IconData icon,
    required VoidCallback onTap,
    double size = 32,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                MangkokBrandColors.orange,
                MangkokBrandColors.orangeDeep,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: MangkokBrandColors.orange.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: size * 0.5,
            color: MangkokBrandColors.cream,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService.streamKategory(),
      builder: (context, snapshot) {
        final categories = snapshot.data ?? [];

        return AnimatedBuilder(
          animation: cart,
          builder: (context, _) {
            final qty = cart.getQty(item.id);
            final nonAktif = item.aktif == false;
            final wajib = hasRequiredVariant(categories, item.id);

            final hasVarian = _hasVarian(item);

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: nonAktif ? null : () => _openCustomize(context),
                borderRadius: BorderRadius.circular(22),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: nonAktif
                        ? MangkokBrandColors.black
                        : MangkokBrandColors.card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: nonAktif
                          ? MangkokBrandColors.cream.withValues(alpha: 0.08)
                          : MangkokBrandColors.orange.withValues(alpha: 0.32),
                    ),
                    boxShadow: nonAktif
                        ? null
                        : [
                            BoxShadow(
                              color: MangkokBrandColors.orange
                                  .withValues(alpha: 0.1),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 7,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MenuNetworkImage(
                                imageUrl: item.image,
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: CalorieBadge(kalori: item.kalori),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: MenuCard.titleStyleForCard(nonAktif),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      PriceFormat.rupiah(item.price),
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: nonAktif
                                            ? MangkokBrandColors.cream
                                                .withValues(alpha: 0.35)
                                            : MangkokBrandColors.yellow,
                                      ),
                                    ),
                                  ),
                                  if (!nonAktif)
                                    qty == 0
                                        ? _pillActionButton(
                                            icon: Icons.add_rounded,
                                            onTap: () => guardCartAction(
                                              context,
                                              () => _onAddToCart(
                                                context,
                                                cart,
                                                wajib: wajib,
                                                hasVarian: hasVarian,
                                              ),
                                            ),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _pillActionButton(
                                                icon: Icons.remove_rounded,
                                                size: 30,
                                                onTap: () => guardCartAction(
                                                  context,
                                                  () => cart.decrementQty(
                                                    item.id,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                child: Text(
                                                  qty.toString(),
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w600,
                                                    color: MangkokBrandColors
                                                        .cream,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              _pillActionButton(
                                                icon: Icons.add_rounded,
                                                size: 30,
                                                onTap: () => guardCartAction(
                                                  context,
                                                  () => _onAddToCart(
                                                    context,
                                                    cart,
                                                    wajib: wajib,
                                                    hasVarian: hasVarian,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static TextStyle titleStyleForCard(bool nonAktif) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: nonAktif
          ? MangkokBrandColors.cream.withValues(alpha: 0.35)
          : MangkokBrandColors.cream,
    );
  }
}

class CalorieBadge extends StatefulWidget {
  final int kalori;

  const CalorieBadge({super.key, required this.kalori});

  @override
  State<CalorieBadge> createState() => _CalorieBadgeState();
}

class _CalorieBadgeState extends State<CalorieBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.72, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: MangkokBrandColors.greenHerb.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: MangkokBrandColors.cream.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          '${widget.kalori} kkal',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
