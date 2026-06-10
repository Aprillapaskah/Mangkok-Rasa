// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'menu_model.dart';
import 'price_format.dart';
import 'menu_service.dart';
import 'tambah_menu_page.dart';
import 'tambah_kategori_page.dart';
import 'tambah_grup_menu.dart';
import 'grup_menu_service.dart';
import 'category_model.dart';
import 'category_service.dart';
import 'edit_kategori_page.dart';
import 'edit_grup_menu_page.dart';
import 'edit_menu_page.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'models/order_notification_event.dart';
import 'services/order_notification_hub.dart';
import 'widgets/order_notification_listener.dart';

class KasirMenuPage extends StatefulWidget {
  const KasirMenuPage({super.key});

  @override
  State<KasirMenuPage> createState() => _KasirMenuPageState();
}

class _KasirMenuPageState extends State<KasirMenuPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const TextStyle _titleStyle = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w600,
    color: MangkokBrandColors.cream,
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    OrderNotificationHub.instance.ensureListening();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrderNotificationListener(
      audience: NotificationAudience.kasir,
      child: Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: AppBar(
        backgroundColor: MangkokBrandColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: MangkokBrandColors.cream,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Kelola menu', style: _titleStyle),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: MangkokBrandColors.orange,
          indicatorWeight: 3,
          labelColor: MangkokBrandColors.cream,
          unselectedLabelColor:
              MangkokBrandColors.cream.withValues(alpha: 0.45),
          dividerColor: MangkokBrandColors.orange.withValues(alpha: 0.12),
          labelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          tabs: const [
            Tab(text: 'Menu utama'),
            Tab(text: 'Kategori varian'),
            Tab(text: 'Grup menu'),
          ],
        ),
      ),
      body: Container(
        decoration: MangkokUi.bodyGradientDecoration,
        child: TabBarView(
          controller: _tabController,
          children: [
            _menuUtama(),
            _kategoriVarian(),
            _grupMenu(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: MangkokBrandColors.orange,
        foregroundColor: MangkokBrandColors.cream,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showTambahMenu(context),
        child: const Icon(Icons.add_rounded),
      ),
    ),
    );
  }

  Widget _menuUtama() {
    return StreamBuilder<List<MenuItemModel>>(
      stream: MenuService.streamMenu(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: MangkokBrandColors.orange),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'Belum ada menu',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream.withValues(alpha: 0.6),
              ),
            ),
          );
        }

        final menus = snapshot.data!;

        final groupedMenus = _groupMenuByGrup(menus);

        return ListView(
          padding: const EdgeInsets.all(12),
          children: groupedMenus.entries.map((entry) {
            final namaGrup = entry.key;
            final items = entry.value;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: MangkokBrandColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: MangkokBrandColors.orange.withValues(alpha: 0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: MangkokBrandColors.black.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  listTileTheme: ListTileThemeData(
                    iconColor: MangkokBrandColors.cream.withValues(alpha: 0.8),
                    textColor: MangkokBrandColors.cream,
                  ),
                ),
                child: ExpansionTile(
                  iconColor: MangkokBrandColors.orange,
                  collapsedIconColor:
                      MangkokBrandColors.cream.withValues(alpha: 0.7),
                  title: Text(
                    namaGrup,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  children: items.map((menu) {
                    return Dismissible(
                      key: Key(menu.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: Colors.red.shade800,
                        child: const Icon(Icons.delete_outline_rounded,
                            color: MangkokBrandColors.cream),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (dlgContext) => _brandAlertDialog(
                            dialogContext: dlgContext,
                            title: 'Hapus menu',
                            content:
                                Text('Yakin ingin menghapus "${menu.title}"?'),
                            cancelLabel: 'Batal',
                            confirmLabel: 'Hapus',
                            confirmColor: Colors.red.shade700,
                          ),
                        );
                      },
                      onDismissed: (direction) async {
                        await MenuService.deleteMenu(menu.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: MangkokBrandColors.card,
                              content: Text(
                                '${menu.title} dihapus',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: MangkokBrandColors.cream,
                                ),
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditMenuPage(menu: menu),
                            ),
                          );
                        },
                        leading: menu.image.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  menu.image,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(Icons.fastfood_rounded,
                                color: MangkokBrandColors.orange
                                    .withValues(alpha: 0.85)),
                        title: Text(
                          menu.title,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${PriceFormat.rupiah(menu.price)} • ${menu.kalori} kkal',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: MangkokBrandColors.cream
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        trailing: Switch(
                          value: menu.aktif,
                          activeThumbColor: MangkokBrandColors.cream,
                          activeTrackColor:
                              MangkokBrandColors.orange.withValues(alpha: 0.55),
                          inactiveThumbColor:
                              MangkokBrandColors.cream.withValues(alpha: 0.45),
                          inactiveTrackColor: MangkokBrandColors.surface,
                          trackOutlineColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.transparent;
                            }
                            return MangkokBrandColors.cream
                                .withValues(alpha: 0.2);
                          }),
                          onChanged: (value) async {
                            await MenuService.updateStatus(menu.id, value);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Map<String, List<MenuItemModel>> _groupMenuByGrup(List<MenuItemModel> menus) {
    final Map<String, List<MenuItemModel>> grouped = {};

    for (var menu in menus) {
      final grup = menu.grupMenu.trim();
      if (grup.isEmpty || grup.toLowerCase() == 'tanpa grup') {
        continue;
      }
      grouped.putIfAbsent(menu.grupMenu, () => []);
      grouped[menu.grupMenu]!.add(menu);
    }

    return grouped;
  }

  Widget _kategoriVarian() {
    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService.streamKategory(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: MangkokBrandColors.orange),
          );
        }

        final kategori = snapshot.data!;

        if (kategori.isEmpty) {
          return Center(
            child: Text(
              'Belum ada kategori varian',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream.withValues(alpha: 0.6),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: kategori.length,
          itemBuilder: (context, index) {
            final item = kategori[index];

            return Dismissible(
              key: Key(item.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                color: Colors.red.shade800,
                child: const Icon(Icons.delete_outline_rounded,
                    color: MangkokBrandColors.cream),
              ),
              confirmDismiss: (direction) async {
                return await showDialog(
                  context: context,
                  builder: (dlgContext) => _brandAlertDialog(
                    dialogContext: dlgContext,
                    title: 'Hapus kategori',
                    content: Text('Yakin hapus "${item.nama}"?'),
                    cancelLabel: 'Batal',
                    confirmLabel: 'Hapus',
                    confirmColor: Colors.red.shade700,
                  ),
                );
              },
              onDismissed: (direction) async {
                await CategoryService.hapusKategori(item.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: MangkokBrandColors.card,
                      content: Text(
                        '${item.nama} dihapus',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: MangkokBrandColors.cream,
                        ),
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditKategoriPage(kategori: item),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: MangkokBrandColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: MangkokBrandColors.orange.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: MangkokBrandColors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nama,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (item.keterangan.isNotEmpty)
                          Text(
                            item.keterangan,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: MangkokBrandColors.cream
                                  .withValues(alpha: 0.55),
                              fontSize: 13,
                            ),
                          ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.varians.map((v) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: MangkokBrandColors.black
                                    .withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: MangkokBrandColors.cream
                                      .withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                v,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: MangkokBrandColors.cream,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _grupMenu() {
    return StreamBuilder<List<String>>(
      stream: GrupMenuService.streamGrupMenu(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: MangkokBrandColors.orange),
          );
        }

        final grupMenu = snapshot.data!;

        if (grupMenu.isEmpty) {
          return Center(
            child: Text(
              'Belum ada grup menu',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: MangkokBrandColors.cream.withValues(alpha: 0.6),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: grupMenu.length,
          itemBuilder: (context, index) {
            final nama = grupMenu[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: MangkokBrandColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: MangkokBrandColors.orange.withValues(alpha: 0.18),
                ),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.layers_rounded,
                  color: MangkokBrandColors.orange.withValues(alpha: 0.9),
                ),
                title: Text(
                  nama,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    color: MangkokBrandColors.cream,
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditGrupMenuPage(namaLama: nama),
                    ),
                  );
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent),
                  onPressed: () {
                    GrupMenuService.hapusGrup(nama);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showTambahMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: MangkokBrandColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MangkokBrandColors.cream.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              ListTile(
                leading: Icon(Icons.fastfood_rounded,
                    color: MangkokBrandColors.orange),
                title: const Text(
                  'Tambah menu',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TambahMenuPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.category_rounded,
                    color: MangkokBrandColors.orange),
                title: const Text(
                  'Tambah kategori varian',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TambahKategoriPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.layers_rounded,
                    color: MangkokBrandColors.orange),
                title: const Text(
                  'Tambah grup menu',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TambahGrupMenuPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

Widget _brandAlertDialog({
  required BuildContext dialogContext,
  required String title,
  required Widget content,
  required String cancelLabel,
  required String confirmLabel,
  required Color confirmColor,
}) {
  return AlertDialog(
    backgroundColor: MangkokBrandColors.card,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    title: Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
        color: MangkokBrandColors.cream,
      ),
    ),
    content: DefaultTextStyle(
      style: TextStyle(
        fontFamily: 'Poppins',
        color: MangkokBrandColors.cream.withValues(alpha: 0.85),
        fontSize: 14,
      ),
      child: content,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(dialogContext, false),
        child: Text(
          cancelLabel,
          style: TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream.withValues(alpha: 0.75),
          ),
        ),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: confirmColor,
          foregroundColor: MangkokBrandColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        onPressed: () => Navigator.pop(dialogContext, true),
        child: Text(
          confirmLabel,
          style: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
