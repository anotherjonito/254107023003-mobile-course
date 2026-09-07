import 'package:flutter/material.dart';

import '../overview_data.dart';
import 'info_card.dart';

/// Menyusun kartu per baris sesuai jumlah kolom. Tinggi kartu mengikuti
/// isinya sehingga teks besar (aksesibilitas) tidak terpotong seperti pada
/// GridView dengan childAspectRatio tetap.
class InfoGrid extends StatelessWidget {
  const InfoGrid({required this.columns, required this.items, super.key});

  final int columns;
  final List<OverviewItem> items;

  static const double spacing = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var start = 0; start < items.length; start += columns)
          Padding(
            padding: EdgeInsets.only(
              bottom: start + columns < items.length ? spacing : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var offset = 0; offset < columns; offset++) ...[
                    if (offset > 0) const SizedBox(width: spacing),
                    Expanded(
                      child: start + offset < items.length
                          ? InfoCard(item: items[start + offset])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
