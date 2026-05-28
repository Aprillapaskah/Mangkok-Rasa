import 'package:flutter/material.dart';
import 'grup_menu_service.dart';
import 'mangkok_brand_colors.dart';
import 'mangkok_ui.dart';

class TambahGrupMenuPage extends StatefulWidget {
  const TambahGrupMenuPage({super.key});

  @override
  State<TambahGrupMenuPage> createState() => _TambahGrupMenuPageState();
}

class _TambahGrupMenuPageState extends State<TambahGrupMenuPage> {
  final TextEditingController _controller = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangkokBrandColors.black,
      appBar: MangkokUi.appBar(title: 'Tambah grup menu'),
      body: MangkokUi.bodyGradient(
        child: Theme(
          data: MangkokUi.darkFormTheme(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: MangkokBrandColors.cream,
                  ),
                  cursorColor: MangkokBrandColors.orange,
                  decoration: MangkokUi.textFieldDecoration(
                    labelText: 'Nama grup menu',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: MangkokGradientButton(
                    label: 'Simpan',
                    busy: loading,
                    onPressed: loading ? null : _simpan,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    final nama = _controller.text.trim();
    if (nama.isEmpty) return;

    setState(() => loading = true);
    try {
      await GrupMenuService.tambahGrup(nama);
      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}
