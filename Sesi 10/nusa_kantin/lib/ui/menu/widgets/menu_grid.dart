import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/common_widgets.dart';
import '../../core/format.dart';
import 'menu_list.dart' show EmptyMenuMessage;

/// Tampilan tablet / landscape (medium & expanded): grid menu.
/// Lebar kolom dibatasi dengan [SliverGridDelegateWithMaxCrossAxisExtent],
/// jumlah kolom menyesuaikan lebar yang tersedia.
class MenuGrid extends StatelessWidget {
  const MenuGrid({
    super.key,
    required this.header,
    required this.items,
    required this.selected,
    required this.quantityOf,
    required this.onTap,
    required this.onAdd,
  });

  final Widget header;
  final List<MenuItem> items;
  final MenuItem? selected;
  final int Function(MenuItem item) quantityOf;
  final ValueChanged<MenuItem> onTap;
  final ValueChanged<MenuItem> onAdd;

  @override
  Widget build(BuildContext context) {
    // Tinggi kartu ikut membesar kalau ukuran teks diperbesar (sampai 200%+),
    // supaya isi kartu tidak overflow.
    final double textScale =
        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 3.0).toDouble();
    final double cardHeight = 150 + 110 * textScale;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: header),
        if (items.isEmpty)
          const SliverToBoxAdapter(child: EmptyMenuMessage())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: cardHeight,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = items[index];
                  return MenuGridCard(
                    item: item,
                    selected: item == selected,
                    quantity: quantityOf(item),
                    onTap: () => onTap(item),
                    onAdd: () => onAdd(item),
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }
}

class MenuGridCard extends StatelessWidget {
  const MenuGridCard({
    super.key,
    required this.item,
    required this.selected,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
  });

  final MenuItem item;
  final bool selected;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return AppCard(
      key: Key('menu_item_${item.id}'),
      padding: EdgeInsets.zero,
      selected: selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 96,
            child: FoodThumb(kategori: item.kategori, borderRadius: 0),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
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
                  const Spacer(),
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
          ),
        ],
      ),
    );
  }
}
