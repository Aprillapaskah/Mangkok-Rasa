import 'package:flutter/material.dart';
import 'menu_model.dart';
import 'price_format.dart';
import 'menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class KategoriMenuPage extends StatefulWidget {
  final List<String> selectedMenus;

  const KategoriMenuPage({
    super.key,
    required this.selectedMenus,
  });

  @override
  State<KategoriMenuPage> createState() => _KategoriMenuPageState();
}

class _KategoriMenuPageState extends State<KategoriMenuPage> {
  late List<String> selectedMenus;

  @override
  void initState() {
    super.initState();
    selectedMenus = List.from(widget.selectedMenus);
  }

  void _toggleMenu(String title, bool selected) {
    setState(() {
      if (selected) {
        selectedMenus.add(title);
      } else {
        selectedMenus.remove(title);
      }
    });
  }

  void _simpan() {
    Navigator.pop(context, selectedMenus);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(
        title: 'Pilih menu',
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _simpan,
          ),
        ],
      ),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: StreamBuilder<List<MenuItemModel>>(
            stream: MenuService.streamMenu(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: MangkokBrandColors.orange,
                  ),
                );
              }

              final menus = snapshot.data!;

              if (menus.isEmpty) {
                return Center(
                  child: Text(
                    'Belum ada menu',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                    ),
                  ),
                );
              }

              return ListView.builder(
                itemCount: menus.length,
                itemBuilder: (context, index) {
                  final menu = menus[index];

                  final isSelected = selectedMenus.contains(menu.title);

                  return CheckboxListTile(
                    title: Text(
                      menu.title,
                      style: const TextStyle(fontFamily: 'Poppins'),
                    ),
                    subtitle: Text(
                      '${PriceFormat.rupiah(menu.price)} • ${menu.kalori} kkal',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                    secondary: menu.image.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              menu.image,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            Icons.fastfood_rounded,
                            color: MangkokBrandColors.cream.withValues(alpha: 0.4),
                          ),
                    value: isSelected,
                    onChanged: (value) {
                      _toggleMenu(menu.title, value ?? false);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
