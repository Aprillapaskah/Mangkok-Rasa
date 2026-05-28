import 'package:flutter/material.dart';

import '../category_model.dart';
import '../category_service.dart';
import '../mangkok_brand_colors.dart';
import '../utils/menu_category_utils.dart';

/// Daftar checkbox kategori varian (tema gelap, sama di tambah/edit menu).
class MenuCategorySelector extends StatelessWidget {
  const MenuCategorySelector({
    super.key,
    required this.selectedNames,
    required this.onChanged,
  });

  final List<String> selectedNames;
  final void Function(String categoryName, bool selected) onChanged;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService.streamKategory(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            'Gagal memuat kategori varian.',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: MangkokBrandColors.cream.withValues(alpha: 0.7),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: CircularProgressIndicator(
                color: MangkokBrandColors.orange,
              ),
            ),
          );
        }

        final data = snapshot.data!;
        if (data.isEmpty) {
          return Text(
            'Belum ada kategori. Tambah di halaman Kategori Varian.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: MangkokBrandColors.cream.withValues(alpha: 0.6),
            ),
          );
        }

        return Column(
          children: data.map((item) {
            final isSelected = selectedNames.contains(item.nama);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: MangkokBrandColors.card,
                border: Border.all(
                  color: MangkokBrandColors.orange.withValues(alpha: 0.18),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    activeColor: MangkokBrandColors.orange,
                    checkColor: MangkokBrandColors.cream,
                    side: BorderSide(
                      color: MangkokBrandColors.cream.withValues(alpha: 0.5),
                    ),
                    onChanged: (val) {
                      if (val == null) return;
                      onChanged(item.nama, val);
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nama,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            color: MangkokBrandColors.cream,
                          ),
                        ),
                        Text(
                          MenuCategoryUtils.tipeLabel(item.tipe),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: MangkokBrandColors.cream.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
