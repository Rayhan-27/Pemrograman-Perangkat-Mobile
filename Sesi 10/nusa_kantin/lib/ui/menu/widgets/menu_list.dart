import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/common_widgets.dart';
import '../../core/format.dart';

/// Tampilan HP (compact): daftar menu vertikal dengan ListView.builder.
/// [header] ikut ter-scroll sebagai item pertama.
class MenuList extends StatelessWidget {
  const MenuList({
    super.key,
    required this.header,
    required this.items,
    required this.quantityOf,
    required this.onTap,
    required this.onAdd,
  });

  final Widget header;
  final List<MenuItem> items;
  final int Function(MenuItem item) quantityOf;
  final ValueChanged<MenuItem> onTap;
  final ValueChanged<MenuItem> onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: items.isEmpty ? 2 : items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (items.isEmpty) return const EmptyMenuMessage();
        final item = items[index - 1];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: MenuListItem(
            item: item,
            quantity: quantityOf(item),
            onTap: () => onTap(item),
            onAdd: () => onAdd(item),
          ),
        );
      },
    );
  }
}

class MenuListItem extends StatelessWidget {
  const MenuListItem({
    super.key,
    required this.item,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return AppCard(
      key: Key('menu_item_${item.id}'),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: FoodThumb(kategori: item.kategori),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 6),
                Text(
                  item.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  item.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        rupiah(item.harga),
                        style: tt.titleSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      AddToCartButton(
                        itemId: item.id,
                        itemName: item.nama,
                        quantity: quantity,
                        onPressed: onAdd,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pesan kalau hasil pencarian / filter kosong.
class EmptyMenuMessage extends StatelessWidget {
  const EmptyMenuMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48, color: cs.outline),
          const SizedBox(height: 12),
          Text(
            'Menu tidak ditemukan',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Coba kata kunci atau kategori lain.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
