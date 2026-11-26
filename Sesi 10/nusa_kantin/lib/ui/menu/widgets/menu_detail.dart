import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/common_widgets.dart';
import '../../core/format.dart';

/// Panel detail satu menu.
///
/// Dipakai di dua tempat: panel samping (tablet) dan bottom sheet (HP).
/// Memakai [LayoutBuilder] supaya susunannya menyesuaikan lebar induknya:
/// lebar >= 520 -> foto di kiri, teks di kanan; lebih sempit -> foto di atas.
class MenuDetail extends StatelessWidget {
  const MenuDetail({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CategoryPill(label: item.kategori),
            RatingLabel(rating: item.rating),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          item.nama,
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          rupiah(item.harga),
          style: tt.titleMedium?.copyWith(
            color: cs.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          item.deskripsi,
          style: tt.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (quantity > 0)
              QuantityStepper(
                value: quantity,
                onIncrement: onAdd,
                onDecrement: onRemove,
              )
            else
              FilledButton.icon(
                key: const Key('detail_add'),
                onPressed: onAdd,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Tambah ke Keranjang'),
              ),
            if (quantity > 0)
              Text(
                'di keranjang',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
          ],
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 520;
        final thumb = FoodThumb(
          kategori: item.kategori,
          borderRadius: 16,
          iconSize: 56,
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 200, height: 200, child: thumb),
              const SizedBox(width: 20),
              Expanded(child: info),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: thumb),
            const SizedBox(height: 16),
            info,
          ],
        );
      },
    );
  }
}
