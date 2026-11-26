import 'package:flutter/material.dart';

import '../../domain/models/menu_item.dart';
import '../core/common_widgets.dart';
import '../core/format.dart';
import '../core/window_size.dart';
import 'menu_view_model.dart';
import 'widgets/menu_detail.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_list.dart';

/// Halaman Menu.
/// - compact (HP portrait): ListView.builder, detail lewat bottom sheet.
/// - medium / expanded (tablet, HP landscape): grid + panel detail di samping.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.viewModel,
    required this.onOpenPesanan,
  });

  final MenuViewModel viewModel;
  final VoidCallback onOpenPesanan;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _add(MenuItem item) {
    widget.viewModel.add(item);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${item.nama} ditambahkan ke pesanan'),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _onTapItem(MenuItem item) {
    final vm = widget.viewModel;
    vm.select(item);
    if (!WindowSize.of(context).isCompact) return; // tablet: detail sudah di samping

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final current = vm.selectedItem ?? item;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: MenuDetail(
              item: current,
              quantity: vm.quantityOf(current),
              onAdd: () => vm.add(current),
              onRemove: () => vm.remove(current),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final size = WindowSize.of(context);

        final header = _MenuHeader(
          searchController: _search,
          categories: vm.categories,
          selectedCategory: vm.selectedCategory,
          onQueryChanged: vm.setQuery,
          onCategorySelected: vm.setCategory,
        );

        final Widget browse = size.isCompact
            ? MenuList(
                header: header,
                items: vm.items,
                quantityOf: vm.quantityOf,
                onTap: _onTapItem,
                onAdd: _add,
              )
            : MenuGrid(
                header: header,
                items: vm.items,
                selected: vm.selectedItem,
                quantityOf: vm.quantityOf,
                onTap: _onTapItem,
                onAdd: _add,
              );

        final content = Column(
          children: [
            Expanded(child: browse),
            if (vm.totalItems > 0)
              _CartBar(
                count: vm.totalItems,
                total: vm.subtotal,
                onOpen: widget.onOpenPesanan,
              ),
          ],
        );

        if (size.isCompact) return content;

        final panelWidth = size == WindowSize.medium ? 300.0 : 380.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: content),
            SizedBox(
              width: panelWidth,
              child: _DetailPanel(
                item: vm.selectedItem,
                quantity: vm.selectedItem == null
                    ? 0
                    : vm.quantityOf(vm.selectedItem!),
                onAdd: () {
                  final item = vm.selectedItem;
                  if (item != null) _add(item);
                },
                onRemove: () {
                  final item = vm.selectedItem;
                  if (item != null) vm.remove(item);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Header: status, promo, pencarian, chip kategori
// ---------------------------------------------------------------------------

IconData _categoryIcon(String? category) {
  switch (category) {
    case 'Makanan Berat':
      return Icons.lunch_dining;
    case 'Cemilan':
      return Icons.bakery_dining;
    case 'Minuman':
      return Icons.local_drink;
    case 'Kopi':
      return Icons.coffee;
    default:
      return Icons.restaurant_menu;
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.onQueryChanged,
    required this.onCategorySelected,
  });

  final TextEditingController searchController;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 10, color: cs.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kantin Buka • Siap Dipesan',
                  style: tt.labelLarge?.copyWith(
                    color: cs.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _PromoBanner(),
          const SizedBox(height: 12),
          TextField(
            key: const Key('search_field'),
            controller: searchController,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari nasi ayam, mie, kopi, es teh...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: cs.surfaceContainer,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Wrap: chip otomatis turun ke baris berikutnya kalau tidak muat.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppChoiceChip(
                key: const Key('chip_Semua'),
                label: 'Semua',
                icon: _categoryIcon(null),
                selected: selectedCategory == null,
                onSelected: () => onCategorySelected(null),
              ),
              for (final category in categories)
                AppChoiceChip(
                  key: Key('chip_$category'),
                  label: category,
                  icon: _categoryIcon(category),
                  selected: selectedCategory == category,
                  onSelected: () => onCategorySelected(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary, cs.primaryContainer],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school, size: 14, color: cs.onPrimary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Promo Kantin Mahasiswa UI',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hemat ${rupiah(MenuViewModel.discountAmount)} Tiap Belanja',
                  style: tt.titleMedium?.copyWith(
                    color: cs.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Voucher otomatis terpasang untuk belanja min. '
                  '${rupiah(MenuViewModel.minSubtotalForDiscount)}.',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onPrimary.withAlpha(225),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.qr_code_scanner, color: cs.primary, size: 32),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Panel detail (tablet) & bar keranjang
// ---------------------------------------------------------------------------

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem? item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = item;
    return Container(
      key: const Key('detail_panel'),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border(
          left: BorderSide(color: cs.outlineVariant.withAlpha(110)),
        ),
      ),
      child: selected == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Pilih menu untuk melihat detail',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: MenuDetail(
                item: selected,
                quantity: quantity,
                onAdd: onAdd,
                onRemove: onRemove,
              ),
            ),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({
    required this.count,
    required this.total,
    required this.onOpen,
  });

  final int count;
  final int total;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      key: const Key('cart_bar'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Material(
        color: cs.inverseSurface,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
              // Teks besar / ruang sempit: susun vertikal supaya tidak overflow.
              final stacked = scale > 1.3 || constraints.maxWidth < 340;

              final info = Row(
                children: [
                  Badge(
                    label: Text('$count'),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.shopping_basket, color: cs.onPrimary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$count Menu Siap Bayar',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onInverseSurface,
                          ),
                        ),
                        Text(
                          rupiah(total),
                          style: tt.titleMedium?.copyWith(
                            color: cs.inversePrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final button = FilledButton(
                key: const Key('open_pesanan'),
                onPressed: onOpen,
                child: const Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Buka Pesanan'),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              );

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [info, const SizedBox(height: 10), button],
                );
              }
              return Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: 12),
                  button,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
