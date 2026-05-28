import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'category_model.dart';
import 'category_service.dart';
import 'menu_model.dart';
import 'menu_service.dart';
import 'price_format.dart';
import 'grup_menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';
import 'utils/menu_category_utils.dart';
import 'widgets/menu_category_selector.dart';
import 'widgets/menu_network_image.dart';

class EditMenuPage extends StatefulWidget {
  final MenuItemModel menu;

  const EditMenuPage({super.key, required this.menu});

  @override
  State<EditMenuPage> createState() => _EditMenuPageState();
}

class _EditMenuPageState extends State<EditMenuPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleC;
  late TextEditingController priceC;
  late TextEditingController kaloriC;
  late TextEditingController deskripsiC;

  String grupMenu = '';
  List<String> selectedKategori = [];

  bool aktif = true;
  File? imageFile;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    titleC = TextEditingController(text: widget.menu.title);
    priceC = TextEditingController(
      text: PriceFormat.digitsOnly(widget.menu.price),
    );
    kaloriC = TextEditingController(text: widget.menu.kalori.toString());
    deskripsiC = TextEditingController(text: widget.menu.deskripsi);

    grupMenu = widget.menu.grupMenu;
    selectedKategori = MenuCategoryUtils.selectedFromMenu(
      kategoriVarian: widget.menu.kategoriVarian,
      kategoriWajib: widget.menu.kategoriWajib,
    );

    aktif = widget.menu.aktif;
  }

  @override
  void dispose() {
    titleC.dispose();
    priceC.dispose();
    kaloriC.dispose();
    deskripsiC.dispose();
    super.dispose();
  }

  Future<Map<String, CategoryModel>> _loadKategoriMap() async {
    final list = await CategoryService.streamKategory().first;
    return {for (final k in list) k.nama: k};
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  void _onKategoriChanged(String nama, bool selected) {
    setState(() {
      if (selected) {
        if (!selectedKategori.contains(nama)) {
          selectedKategori.add(nama);
        }
      } else {
        selectedKategori.remove(nama);
      }
    });
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      String imageUrl = widget.menu.image;

      if (imageFile != null) {
        imageUrl = await MenuService.uploadImage(imageFile!);
      }

      final kategoriMap = await _loadKategoriMap();
      final split = MenuCategoryUtils.splitForMenuFields(
        selectedNames: selectedKategori,
        kategoriByName: kategoriMap,
      );

      await MenuService.updateMenu(
        id: widget.menu.id,
        title: titleC.text.trim(),
        price: PriceFormat.parse(priceC.text),
        kalori: int.parse(kaloriC.text),
        deskripsi: deskripsiC.text.trim(),
        image: imageUrl,
        grupMenu: grupMenu,
        kategoriVarian: split.varian,
        kategoriWajib: split.wajib,
        aktif: aktif,
      );

      await CategoryService.syncMenuToCategories(
        menuId: widget.menu.id,
        selectedCategoryNames: selectedKategori,
        allCategories: kategoriMap.values.toList(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: const Text(
            'Menu berhasil diperbarui',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Edit menu'),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: MangkokBrandColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: MangkokBrandColors.orange
                              .withValues(alpha: 0.22),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: imageFile != null
                          ? Image.file(imageFile!, fit: BoxFit.cover)
                          : MenuNetworkImage(
                              imageUrl: widget.menu.image,
                              height: 120,
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: titleC,
                    decoration: const InputDecoration(labelText: 'Nama menu'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Tidak boleh kosong' : null,
                  ),
                  TextFormField(
                    controller: priceC,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      hintText: '10.000',
                    ),
                  ),
                  TextFormField(
                    controller: kaloriC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Kalori'),
                  ),
                  TextFormField(
                    controller: deskripsiC,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<List<String>>(
                    stream: GrupMenuService.streamGrupMenu(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox.shrink();

                      return DropdownButtonFormField<String>(
                        key: ValueKey<String?>(
                          grupMenu.isEmpty ? '' : grupMenu,
                        ),
                        initialValue: grupMenu.isEmpty ? null : grupMenu,
                        hint: const Text('Pilih grup menu'),
                        dropdownColor: MangkokBrandColors.card,
                        items: snapshot.data!
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          setState(() => grupMenu = val ?? '');
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kategori varian',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: MangkokBrandColors.cream,
                    ),
                  ),
                  const SizedBox(height: 10),
                  MenuCategorySelector(
                    selectedNames: selectedKategori,
                    onChanged: _onKategoriChanged,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text(
                      'Tersedia',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream,
                      ),
                    ),
                    value: aktif,
                    activeThumbColor: MangkokBrandColors.orange,
                    onChanged: (v) => setState(() => aktif = v),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: MangkokGradientButton(
                      label: 'Simpan',
                      busy: isLoading,
                      onPressed: isLoading ? null : simpan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
