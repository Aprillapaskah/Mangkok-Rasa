// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'kategori_menu_page.dart';
import 'category_model.dart';
import 'price_format.dart';
import 'category_service.dart';
import 'menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class TambahKategoriPage extends StatefulWidget {
  const TambahKategoriPage({super.key});

  @override
  State<TambahKategoriPage> createState() => _TambahKategoriPageState();
}

class _TambahKategoriPageState extends State<TambahKategoriPage> {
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

  final TextEditingController namaController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();

  List<String> varians = [];

  /// MENU
  List<String> selectedMenus = [];
  Map<String, String> menuMap = {};

  /// 🔥 TAMBAHAN
  Map<String, int> varianHarga = {};
  Map<String, bool> varianStatus = {};

  /// 🔥 FIX TIPE (KONSISTEN)
  String tipeVarian = "single_required";

  @override
  void initState() {
    super.initState();
    loadMenuMap();
  }

  /// ================= LOAD MENU =================
  Future<void> loadMenuMap() async {
    final menus = await MenuService.streamMenu().first;

    for (var m in menus) {
      menuMap[m.title] = m.id;
    }
  }

  //================ TAMBAH VARIAN =================

  void tambahVarianDialog() {
    TextEditingController nama = TextEditingController();
    TextEditingController harga = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => Theme(
        data: MangkokUi.darkFormTheme(dialogContext),
        child: AlertDialog(
          backgroundColor: MangkokBrandColors.card,
          titleTextStyle: _judulSectionPutih,
          title: const Text("Tambah Varian"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nama,
                decoration: const InputDecoration(
                  hintText: "Nama varian",
                ),
              ),
              TextField(
                controller: harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: "Harga tambahan",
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

                    varianHarga[nama.text] = int.tryParse(harga.text) ?? 0;
                    varianStatus[nama.text] = true;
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
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
              ),
            )
          ],
        ),
      ),
    );
  }

  //================ PILIH MENU =================

  Future<void> pilihMenu() async {
    final hasilAkhir = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KategoriMenuPage(
          selectedMenus: selectedMenus,
        ),
      ),
    );

    if (hasilAkhir != null) {
      setState(() {
        selectedMenus = List<String>.from(hasilAkhir);
      });
    }
  }

  //================ CONVERT NAMA → ID =================

  List<String> convertToMenuIds(List<String> menuNames) {
    return menuNames.map((name) {
      return menuMap[name] ?? name;
    }).toList();
  }

  //================ SIMPAN =================

  Future<void> simpanKategori() async {
    if (namaController.text.isEmpty) return;

    final kategori = CategoryModel(
      id: "",
      nama: namaController.text,
      keterangan: keteranganController.text,
      varians: varians,
      menus: convertToMenuIds(selectedMenus),
      varianStatus: varianStatus,
      varianHarga: varianHarga,
      tipe: tipeVarian,
    );

    await CategoryService.tambahKategori(kategori);

    Navigator.pop(context);
  }

  //================ UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(
        title: 'Tambahkan kategori varian',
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
                const Text("Nama*", style: _judulPutih),
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    hintText: "Cth: Level Pedas",
                  ),
                ),

                const SizedBox(height: 20),

                const Text("Keterangan", style: _judulPutih),
                TextField(
                  controller: keteranganController,
                ),

                /// ================= TIPE =================
                const SizedBox(height: 20),
                const Text(
                  "Tipe Varian",
                  style: _judulSectionPutih,
                ),

                RadioListTile(
                  title: const Text('Wajib pilih 1', style: _opsiRadioPutih),
                  value: "single_required",
                  groupValue: tipeVarian,
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),

                RadioListTile(
                  title: const Text(
                    'Opsional (pilih 1 / boleh kosong)',
                    style: _opsiRadioPutih,
                  ),
                  value: "optional_single",
                  groupValue: tipeVarian,
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),

                RadioListTile(
                  title: const Text('Boleh pilih banyak', style: _opsiRadioPutih),
                  value: "multi_optional",
                  groupValue: tipeVarian,
                  onChanged: (val) {
                    setState(() => tipeVarian = val!);
                  },
                ),

                const SizedBox(height: 25),

                const Text(
                  "Varian",
                  style: _judulSectionPutih,
                ),

                const SizedBox(height: 10),

                varians.isEmpty
                    ? const Text(
                        "Belum ada varian",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white54,
                        ),
                      )
                    : Column(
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
                                    TextEditingController hargaController =
                                        TextEditingController(
                                      text: (varianHarga[v] ?? 0).toString(),
                                    );

                                    showDialog(
                                      context: context,
                                      builder: (dialogContext) => Theme(
                                        data: MangkokUi.darkFormTheme(
                                            dialogContext),
                                        child: AlertDialog(
                                          backgroundColor:
                                              MangkokBrandColors.card,
                                          titleTextStyle: _judulSectionPutih,
                                          title: Text("Edit Harga $v"),
                                          content: TextField(
                                            controller: hargaController,
                                            keyboardType: TextInputType.number,
                                          ),
                                          actions: [
                                            ElevatedButton(
                                              onPressed: () {
                                                setState(() {
                                                  varianHarga[v] =
                                                      int.tryParse(
                                                              hargaController
                                                                  .text) ??
                                                      0;
                                                });
                                                Navigator.pop(context);
                                              },
                                              child: const Text("Simpan"),
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      varians.remove(v);
                                      varianHarga.remove(v);
                                      varianStatus.remove(v);
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                const SizedBox(height: 10),

                Center(
                  child: TextButton.icon(
                    onPressed: tambahVarianDialog,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(
                      "Tambah Varian",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const Divider(height: 30),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    "Menu yang Memiliki Varian Ini",
                    style: _judulPutih,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.white70,
                  ),
                  onTap: pilihMenu,
                ),

                if (selectedMenus.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: selectedMenus.map((menu) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          "• $menu",
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white70,
                          ),
                        ),
                      );
                    }).toList(),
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
            onPressed: simpanKategori,
          ),
        ),
      ),
    );
  }
}
