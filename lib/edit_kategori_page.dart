// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'package:flutter/material.dart';
import 'category_model.dart';
import 'price_format.dart';
import 'category_service.dart';
import 'menu_model.dart';
import 'menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class EditKategoriPage extends StatefulWidget {
  final CategoryModel kategori;

  const EditKategoriPage({
    super.key,
    required this.kategori,
  });

  @override
  State<EditKategoriPage> createState() => _EditKategoriPageState();
}

class _EditKategoriPageState extends State<EditKategoriPage> {
  static const TextStyle _judulPutih = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: Colors.white,
  );

  static const TextStyle _judulSectionPutih = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w700,
    fontSize: 15,
    color: Colors.white,
  );

  static const TextStyle _opsiRadioPutih = TextStyle(
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w500,
    fontSize: 14,
    color: Colors.white,
    height: 1.35,
  );

  static const TextStyle _teksSekunderPutih = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 13,
    color: Colors.white70,
  );

  final TextEditingController namaController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();

  List<String> varians = [];
  List<String> selectedMenus = [];

  /// STATUS & HARGA
  Map<String, bool> varianStatus = {};
  Map<String, int> varianHarga = {};

  /// 🔥 TIPE VARIAN (FIXED STANDARD)
  String tipeVarian = "optional_multi";

  @override
  void initState() {
    super.initState();

    namaController.text = widget.kategori.nama;
    keteranganController.text = widget.kategori.keterangan;

    varians = List.from(widget.kategori.varians);
    selectedMenus = List.from(widget.kategori.menus);

    varianStatus = Map<String, bool>.from(widget.kategori.varianStatus);
    varianHarga = Map<String, int>.from(widget.kategori.varianHarga);

    /// 🔥 FIX mapping tipe lama → baru
    if (widget.kategori.tipe == "single_required") {
      tipeVarian = "wajib";
    } else if (widget.kategori.tipe == "multi_optional") {
      tipeVarian = "optional_multi";
    } else {
      tipeVarian = widget.kategori.tipe;
    }

    /// DEFAULT
    for (var v in varians) {
      varianStatus.putIfAbsent(v, () => true);
      varianHarga.putIfAbsent(v, () => 0);
    }
  }

  //================ TAMBAH VARIAN =================
  void tambahVarian() {
    TextEditingController nama = TextEditingController();
    TextEditingController harga = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => Theme(
        data: MangkokUi.darkFormTheme(dialogContext),
        child: AlertDialog(
          backgroundColor: MangkokBrandColors.card,
          titleTextStyle: _judulSectionPutih,
          title: const Text('Tambah Varian'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(
                  hintText: 'Nama varian',
                ),
              ),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Harga tambahan',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
              child: const Text(
                'Batal',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (nama.text.isNotEmpty) {
                  setState(() {
                    varians.add(nama.text);
                    varianStatus[nama.text] = true;
                    varianHarga[nama.text] = int.tryParse(harga.text) ?? 0;
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MangkokBrandColors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Tambah',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //================ PILIH MENU =================
  void pilihMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: MangkokBrandColors.card,
      builder: (sheetContext) {
        return Theme(
          data: MangkokUi.darkFormTheme(sheetContext).copyWith(
            listTileTheme: const ListTileThemeData(
              titleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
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

              return ListView(
                children: menus.map((menu) {
                  final isSelected = selectedMenus.contains(menu.id);

                  return ListTile(
                    title: Text(menu.title),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Colors.greenAccent)
                        : null,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedMenus.remove(menu.id);
                        } else {
                          selectedMenus.add(menu.id);
                        }
                      });
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              );
            },
          ),
        );
      },
    );
  }

  //================ SIMPAN =================
  Future<void> simpan() async {
    final updated = CategoryModel(
      id: widget.kategori.id,
      nama: namaController.text,
      keterangan: keteranganController.text,
      varians: varians,
      menus: selectedMenus,
      varianStatus: varianStatus,
      varianHarga: varianHarga,
      tipe: tipeVarian,
    );

    await CategoryService.updateKategori(updated);

    // ignore: use_build_context_synchronously
    Navigator.pop(context);
  }

  //================ UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(
        title: 'Rincian kategori varian',
        titleColor: Colors.white,
      ),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context).copyWith(
            listTileTheme: const ListTileThemeData(
              titleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Colors.white,
              ),
              subtitleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ID: ${widget.kategori.id}',
                  style: _teksSekunderPutih,
                ),
                const SizedBox(height: 20),
                const Text('Nama*', style: _judulPutih),
                TextField(controller: namaController),
                const SizedBox(height: 20),
                const Text('Keterangan', style: _judulPutih),
                TextField(controller: keteranganController),
                const SizedBox(height: 20),
                const Text('Tipe Varian', style: _judulSectionPutih),
                RadioListTile(
                  title: const Text('Wajib pilih 1', style: _opsiRadioPutih),
                  value: 'wajib',
                  // ignore: deprecated_member_use
                  groupValue: tipeVarian,
                  // ignore: deprecated_member_use
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),
                RadioListTile(
                  title: const Text(
                    'Pilih 1 (boleh kosong)',
                    style: _opsiRadioPutih,
                  ),
                  value: 'optional_single',
                  groupValue: tipeVarian,
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),
                RadioListTile(
                  title: const Text(
                    'Bisa pilih banyak (opsional)',
                    style: _opsiRadioPutih,
                  ),
                  value: 'optional_multi',
                  groupValue: tipeVarian,
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Varian', style: _judulSectionPutih),
                    Text(
                      'Tekan lama untuk hapus',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.redAccent.shade200,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Column(
                  children: varians.map((v) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        v,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Harga: ${PriceFormat.rupiah(varianHarga[v] ?? 0)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white70,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            color: Colors.white,
                            onPressed: () {
                              final hargaController = TextEditingController(
                                text: (varianHarga[v] ?? 0).toString(),
                              );

                              showDialog(
                                context: context,
                                builder: (dialogContext) => Theme(
                                  data: MangkokUi.darkFormTheme(dialogContext),
                                  child: AlertDialog(
                                    backgroundColor: MangkokBrandColors.card,
                                    titleTextStyle: _judulSectionPutih,
                                    title: Text('Edit Harga $v'),
                                    content: TextField(
                                      controller: hargaController,
                                      keyboardType: TextInputType.number,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white70,
                                        ),
                                        child: const Text(
                                          'Batal',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            varianHarga[v] = int.tryParse(
                                                  hargaController.text,
                                                ) ??
                                                0;
                                          });
                                          Navigator.pop(context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              MangkokBrandColors.orange,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text(
                                          'Simpan',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          Switch(
                            value: varianStatus[v] ?? true,
                            onChanged: (value) {
                              setState(() {
                                varianStatus[v] = value;
                              });
                            },
                          ),
                        ],
                      ),
                      onLongPress: () {
                        setState(() {
                          varians.remove(v);
                          varianStatus.remove(v);
                          varianHarga.remove(v);
                        });
                      },
                    );
                  }).toList(),
                ),
                TextButton.icon(
                  onPressed: tambahVarian,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Tambah Varian',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
                const Divider(height: 30),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Menu yang Memiliki Varian Ini',
                    style: _judulPutih,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.white70,
                  ),
                  onTap: pilihMenu,
                ),
                StreamBuilder<List<MenuItemModel>>(
                  stream: MenuService.streamMenu(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();

                    final menus = snapshot.data!;

                    final selectedMenuNames = menus
                        .where((m) => selectedMenus.contains(m.id))
                        .map((m) => m.title)
                        .toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: selectedMenuNames.map((name) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '• $name',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white70,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: MangkokBrandColors.surface,
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: SizedBox(
          height: 52,
          child: MangkokGradientButton(
            label: 'Simpan',
            onPressed: simpan,
          ),
        ),
      ),
    );
  }
}
