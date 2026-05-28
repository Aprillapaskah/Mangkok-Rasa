import 'package:flutter/material.dart';
import 'grup_menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class EditGrupMenuPage extends StatefulWidget {
  final String namaLama;

  const EditGrupMenuPage({super.key, required this.namaLama});

  @override
  State<EditGrupMenuPage> createState() => _EditGrupMenuPageState();
}

class _EditGrupMenuPageState extends State<EditGrupMenuPage> {
  late TextEditingController controller;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.namaLama);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final namaBaru = controller.text.trim();

    if (namaBaru.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MangkokBrandColors.card,
          content: const Text(
            'Nama tidak boleh kosong',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream,
            ),
          ),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    await GrupMenuService.editGrup(widget.namaLama, namaBaru);

    setState(() => isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: MangkokBrandColors.card,
        content: const Text(
          'Grup berhasil diperbarui',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: MangkokBrandColors.cream,
          ),
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Edit grup menu'),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                  ),
                  cursorColor: MangkokBrandColors.orange,
                  decoration: MangkokUi.textFieldDecoration(
                    labelText: 'Nama grup',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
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
    );
  }
}
