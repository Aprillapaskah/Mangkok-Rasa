import 'package:flutter/material.dart';

import 'floating_cart_bar.dart';
import 'menu_model.dart';
import 'menu_page.dart';
import 'menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'services/store_status_service.dart';
import 'utils/calorie_menu_utils.dart';
import 'widgets/store_closed_view.dart';

/// Menu rekomendasi kalori: makanan + minuman saja (tanpa tab kategori penuh).
class MenuCaloriePage extends StatefulWidget {
  const MenuCaloriePage({
    super.key,
    required this.targetKalori,
    required this.orderType,
  });

  final double targetKalori;
  final String orderType;

  @override
  State<MenuCaloriePage> createState() => _MenuCaloriePageState();
}

class _MenuCaloriePageState extends State<MenuCaloriePage> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: StoreStatusService.streamIsOpen(),
      builder: (context, storeSnap) {
        final isOpen = storeSnap.data ?? true;
        if (!isOpen) {
          return StoreClosedView(
            onBack: () => Navigator.maybePop(context),
          );
        }
        return _buildScaffold(context);
      },
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final perMeal = CalorieMenuUtils.perMealKalori(widget.targetKalori);

    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: AppBar(
        backgroundColor: MangkokBrandColors.surface.withValues(alpha: 0.94),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: MangkokBrandColors.cream,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Rekomendasi menu',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: MangkokBrandColors.orange.withValues(alpha: 0.12),
          ),
        ),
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
            stops: const [0, 0.28, 1],
          ),
        ),
        child: Stack(
          children: [
            StreamBuilder<List<MenuItemModel>>(
              stream: MenuService.streamMenu(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat menu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: MangkokBrandColors.cream.withValues(alpha: 0.8),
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

                final foods = CalorieMenuUtils.recommendedFood(
                  snapshot.data!,
                  widget.targetKalori,
                );
                final drinks = CalorieMenuUtils.recommendedDrinks(
                  snapshot.data!,
                  widget.targetKalori,
                );

                if (foods.isEmpty && drinks.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Belum ada menu yang cocok dengan target\n'
                        '${perMeal.toStringAsFixed(0)} kkal per waktu makan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          height: 1.45,
                          color: MangkokBrandColors.cream.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  children: [
                    _CalorieTargetBanner(
                      dailyKalori: widget.targetKalori,
                      perMealKalori: perMeal,
                    ),
                    const SizedBox(height: 20),
                    if (foods.isNotEmpty) ...[
                      _SectionHeader(
                        icon: Icons.restaurant_rounded,
                        title: 'Menu rekomendasi',
                        subtitle:
                            '≤ ${perMeal.toStringAsFixed(0)} kkal per porsi',
                      ),
                      const SizedBox(height: 12),
                      _MenuGrid(
                        items: foods,
                        orderType: widget.orderType,
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (drinks.isNotEmpty) ...[
                      _SectionHeader(
                        icon: Icons.local_cafe_rounded,
                        title: 'Minuman rekomendasi',
                        subtitle:
                            'Grup minuman • ≤ ${perMeal.toStringAsFixed(0)} kkal',
                      ),
                      const SizedBox(height: 12),
                      _MenuGrid(
                        items: drinks,
                        orderType: widget.orderType,
                      ),
                    ],
                  ],
                );
              },
            ),
            FloatingCartBar(orderType: widget.orderType),
          ],
        ),
      ),
    );
  }
}

class _CalorieTargetBanner extends StatelessWidget {
  const _CalorieTargetBanner({
    required this.dailyKalori,
    required this.perMealKalori,
  });

  final double dailyKalori;
  final double perMealKalori;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MangkokBrandColors.orange.withValues(alpha: 0.22),
            MangkokBrandColors.card.withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MangkokBrandColors.orange.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Target harian ${dailyKalori.toStringAsFixed(0)} kkal',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: MangkokBrandColors.cream,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '≈ ${perMealKalori.toStringAsFixed(0)} kkal / waktu makan',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: MangkokBrandColors.yellow,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: MangkokBrandColors.orange, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: MangkokBrandColors.cream,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuGrid extends StatelessWidget {
  const _MenuGrid({
    required this.items,
    required this.orderType,
  });

  final List<MenuItemModel> items;
  final String orderType;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        return MenuCard(
          item: items[index],
          orderType: orderType,
        );
      },
    );
  }
}
