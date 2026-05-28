// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'menu_model.dart';
import 'price_format.dart';
import 'category_model.dart';
import 'category_service.dart';
import 'cart_controller.dart';
import 'navigation/role_navigation.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'widgets/menu_network_image.dart';

class CustomizeMenuPage extends StatefulWidget {
  final MenuItemModel menu;
  final String orderType;

  const CustomizeMenuPage({
    super.key,
    required this.menu,
    required this.orderType,
  });

  @override
  State<CustomizeMenuPage> createState() => _CustomizeMenuPageState();
}

class _CustomizeMenuPageState extends State<CustomizeMenuPage> {
  int qty = 1;

  Map<String, List<String>> selectedVarian = {};

  int hitungHargaVarian(List<CategoryModel> kategoriMenu) {
    int total = 0;

    for (var kategori in kategoriMenu) {
      final selectedList = selectedVarian[kategori.nama] ?? [];

      for (var v in selectedList) {
        total += kategori.varianHarga[v] ?? 0;
      }
    }

    return total;
  }

  bool isValidSelection(List<CategoryModel> kategoriMenu) {
    for (var kategori in kategoriMenu) {
      if (kategori.tipe == 'wajib' || kategori.tipe == 'single_required') {
        final selected = selectedVarian[kategori.nama] ?? [];
        if (selected.isEmpty) return false;
      }
    }
    return true;
  }

  void _addToCart({
    required List<String> varian,
    required int hargaVarian,
  }) {
    CartController.instance.addItem(
      widget.menu,
      qty,
      varian,
      hargaVarian,
    );
    RoleNavigation.popAfterAddToCart(context);
  }

  Widget qtyButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                MangkokBrandColors.orange.withValues(alpha: 0.95),
                MangkokBrandColors.orangeDeep,
              ],
            ),
          ),
          child: Icon(icon, size: 20, color: MangkokBrandColors.cream),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(
        title: 'Sesuaikan menu',
        titleColor: Colors.white,
      ),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MangkokBrandColors.card,
                  border: Border(
                    bottom: BorderSide(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    MenuNetworkImage(
                      imageUrl: widget.menu.image,
                      width: 88,
                      height: 88,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.menu.title,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            PriceFormat.rupiah(widget.menu.price),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              color: MangkokBrandColors.yellow,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (widget.menu.deskripsi.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.menu.deskripsi,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                height: 1.4,
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<CategoryModel>>(
                  stream: CategoryService.streamKategory(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: MangkokBrandColors.orange,
                        ),
                      );
                    }

                    final kategoriMenu = snapshot.data!
                        .where((k) => k.menus.contains(widget.menu.id))
                        .toList();

                    final totalHarga =
                        (widget.menu.price + hitungHargaVarian(kategoriMenu)) *
                            qty;

                    final isValid = isValidSelection(kategoriMenu);

                    if (kategoriMenu.isEmpty) {
                      return Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: Text(
                                'Menu ini tidak memiliki varian',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ),
                          _bottomBar(
                            totalHarga: totalHarga,
                            isValid: true,
                            onAdd: () => _addToCart(
                              varian: const [],
                              hargaVarian: 0,
                            ),
                            label:
                                'Tambah ke keranjang — ${PriceFormat.rupiah(totalHarga)}',
                          ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: ListView(
                            children: kategoriMenu.map((kategori) {
                              final varians = kategori.varians;
                              final selectedList =
                                  selectedVarian[kategori.nama] ?? [];

                              final isWajib = kategori.tipe == 'wajib' ||
                                  kategori.tipe == 'single_required';
                              final isSingle =
                                  kategori.tipe == 'optional_single';
                              final isMulti = kategori.tipe == 'optional_multi' ||
                                  kategori.tipe == 'multi_optional';

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 16, 16, 8),
                                    child: Text(
                                      '${kategori.nama} ${isWajib ? '(Wajib pilih 1)' : isSingle ? '(Pilih 1 / boleh kosong)' : '(Bisa pilih banyak / opsional)'}',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (varians.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Text(
                                        'Belum ada varian',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          color: Colors.white.withValues(
                                            alpha: 0.72,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    ...varians.map((v) {
                                      final selected =
                                          selectedList.contains(v);
                                      final harga =
                                          kategori.varianHarga[v] ?? 0;

                                      if (isWajib || isSingle) {
                                        return RadioListTile<String>(
                                          activeColor:
                                              MangkokBrandColors.orange,
                                          title: Text(
                                            v,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              color: Colors.white,
                                            ),
                                          ),
                                          subtitle: harga > 0
                                              ? Text(
                                                  PriceFormat.rupiah(harga),
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.7,
                                                    ),
                                                  ),
                                                )
                                              : null,
                                          value: v,
                                          groupValue: selectedList.isNotEmpty
                                              ? selectedList[0]
                                              : null,
                                          onChanged: (val) {
                                            setState(() {
                                              selectedVarian[kategori.nama] = [
                                                val!
                                              ];
                                            });
                                          },
                                        );
                                      }

                                      if (isMulti) {
                                        return CheckboxListTile(
                                          activeColor:
                                              MangkokBrandColors.orange,
                                          title: Text(
                                            v,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              color: Colors.white,
                                            ),
                                          ),
                                          subtitle: harga > 0
                                              ? Text(
                                                  PriceFormat.rupiah(harga),
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.7,
                                                    ),
                                                  ),
                                                )
                                              : null,
                                          value: selected,
                                          onChanged: (val) {
                                            setState(() {
                                              selectedVarian[kategori.nama] ??=
                                                  [];

                                              if (val == true) {
                                                if (!selectedVarian[
                                                        kategori.nama]!
                                                    .contains(v)) {
                                                  selectedVarian[
                                                          kategori.nama]!
                                                      .add(v);
                                                }
                                              } else {
                                                selectedVarian[kategori.nama]!
                                                    .remove(v);
                                              }
                                            });
                                          },
                                        );
                                      }

                                      return const SizedBox();
                                    }),
                                  Divider(
                                    color: MangkokBrandColors.cream
                                        .withValues(alpha: 0.08),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                        _bottomBar(
                          totalHarga: totalHarga,
                          isValid: isValid,
                          onAdd: isValid
                              ? () {
                                  final semuaVarian = <String>[];
                                  selectedVarian.forEach((_, v) {
                                    semuaVarian.addAll(v);
                                  });
                                  _addToCart(
                                    varian: semuaVarian,
                                    hargaVarian:
                                        hitungHargaVarian(kategoriMenu),
                                  );
                                }
                              : null,
                          label: isValid
                              ? 'Tambah ke keranjang — ${PriceFormat.rupiah(totalHarga)}'
                              : 'Pilih varian wajib dulu',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar({
    required int totalHarga,
    required bool isValid,
    required VoidCallback? onAdd,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: MangkokBrandColors.surface,
        border: Border(
          top: BorderSide(
            color: MangkokBrandColors.orange.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Row(
        children: [
          qtyButton(Icons.remove_rounded, () {
            if (qty > 1) setState(() => qty--);
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              qty.toString(),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          qtyButton(Icons.add_rounded, () {
            setState(() => qty++);
          }),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 48,
              child: MangkokGradientButton(
                label: label,
                onPressed: onAdd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
