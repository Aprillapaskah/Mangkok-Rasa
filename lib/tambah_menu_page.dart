// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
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

class TambahMenuPage extends StatefulWidget {
  const TambahMenuPage({super.key});

  @override
  State<TambahMenuPage> createState() => _TambahMenuPageState();
}

class _TambahMenuPageState extends State<TambahMenuPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();
  final TextEditingController deskripsiController = TextEditingController();
  final TextEditingController stokController = TextEditingController();
  final TextEditingController kaloriController = TextEditingController();

  bool stokAktif = true;
  bool stokTerbatas = false;
  bool loading = false;

  String? grupMenuTerpilih;
  List<String> selectedKategori = [];

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    deskripsiController.dispose();
    stokController.dispose();
    kaloriController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked != null && mounted) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<Map<String, CategoryModel>> _loadKategoriMap() async {
    final list = await CategoryService.streamKategory().first;
    return {for (final k in list) k.nama: k};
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

  Future<void> _simpanMenu() async {
    if (namaController.text.trim().isEmpty ||
        hargaController.text.trim().isEmpty ||
        grupMenuTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: const Text(
            'Nama, harga, dan grup menu wajib diisi.',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      String imageUrl = '';

      if (_imageFile != null) {
        imageUrl = await MenuService.uploadImage(_imageFile!);
      }

      final kategoriMap = await _loadKategoriMap();
      final split = MenuCategoryUtils.splitForMenuFields(
        selectedNames: selectedKategori,
        kategoriByName: kategoriMap,
      );

      final menu = MenuItemModel(
        id: '',
        title: namaController.text.trim(),
        price: PriceFormat.parse(hargaController.text),
        grupMenu: grupMenuTerpilih!,
        image: imageUrl,
        aktif: stokAktif,
        deskripsi: deskripsiController.text.trim(),
        kategoriWajib: split.wajib,
        kategoriVarian: split.varian,
        kalori: int.tryParse(kaloriController.text) ?? 0,
      );

      final menuId = await MenuService.addMenu(menu);

      await CategoryService.syncMenuToCategories(
        menuId: menuId,
        selectedCategoryNames: selectedKategori,
        allCategories: kategoriMap.values.toList(),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan menu: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _pilihGrupMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: MangkokBrandColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Theme(
          data: MangkokUi.darkFormTheme(sheetContext),
          child: StreamBuilder<List<String>>(
            stream: GrupMenuService.streamGrupMenu(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: MangkokBrandColors.orange,
                    ),
                  ),
                );
              }

              final grupMenu = snapshot.data!;

              return ListView(
                shrinkWrap: true,
                children: grupMenu.map((grup) {
                  return ListTile(
                    title: Text(
                      grup,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: MangkokBrandColors.cream,
                      ),
                    ),
                    onTap: () {
                      setState(() => grupMenuTerpilih = grup);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Tambah menu'),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _textField(
                      label: 'Nama*',
                      hint: 'Cth: Nasi Goreng',
                      controller: namaController,
                    ),
                    const SizedBox(height: 16),
                    _imagePicker(),
                    const SizedBox(height: 16),
                    _textField(
                      label: 'Harga*',
                      hint: '10.000',
                      keyboardType: TextInputType.number,
                      controller: hargaController,
                      inputFormatters: [RupiahInputFormatter()],
                    ),
                    const SizedBox(height: 16),
                    _selectTile(
                      title: 'Grup menu*',
                      value: grupMenuTerpilih ?? 'Pilih grup menu',
                      onTap: _pilihGrupMenu,
                    ),
                    const SizedBox(height: 20),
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
                    _textField(
                      label: 'Deskripsi',
                      hint: 'Deskripsi menu',
                      maxLines: 3,
                      controller: deskripsiController,
                    ),
                    const SizedBox(height: 16),
                    _textField(
                      label: 'Kalori',
                      hint: 'cth: 450',
                      keyboardType: TextInputType.number,
                      controller: kaloriController,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: MangkokGradientButton(
                    label: 'Simpan menu',
                    busy: loading,
                    onPressed: loading ? null : _simpanMenu,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            color: MangkokBrandColors.cream,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream,
          ),
          cursorColor: MangkokBrandColors.orange,
          decoration: MangkokUi.textFieldDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _selectTile({
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: MangkokBrandColors.cream.withValues(alpha: 0.12),
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: MangkokBrandColors.cream,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: MangkokBrandColors.cream.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: MangkokBrandColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: MangkokBrandColors.orange.withValues(alpha: 0.22),
          ),
        ),
        child: _imageFile == null
            ? Center(
                child: Icon(
                  Icons.add_a_photo_rounded,
                  size: 40,
                  color: MangkokBrandColors.cream.withValues(alpha: 0.4),
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(_imageFile!, fit: BoxFit.cover),
              ),
      ),
    );
  }
}
