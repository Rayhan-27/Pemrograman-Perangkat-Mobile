import 'package:flutter/material.dart';

import '../menu/menu_screen.dart';
import '../menu/menu_view_model.dart';
import '../pesanan/pesanan_screen.dart';
import 'window_size.dart';

/// Kerangka aplikasi: 2 halaman (Menu, Pesanan) dengan navigasi adaptif.
/// - compact (< 600)   : NavigationBar di bawah (HP)
/// - medium / expanded : NavigationRail di kiri (tablet / HP landscape)
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  Widget _cartIcon(MenuViewModel vm, IconData icon) => Badge(
        isLabelVisible: vm.totalItems > 0,
        label: Text('${vm.totalItems}'),
        child: Icon(icon),
      );

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final size = WindowSize.of(context);

    final body = Column(
      children: [
        const _AppTopBar(),
        Expanded(
          child: IndexedStack(
            index: _index,
            children: [
              MenuScreen(viewModel: vm, onOpenPesanan: () => _go(1)),
              PesananScreen(viewModel: vm, onBrowseMenu: () => _go(0)),
            ],
          ),
        ),
      ],
    );

    if (size.isCompact) {
      return Scaffold(
        // SafeArea: isi tidak tertutup notch / status bar.
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _go,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.restaurant_menu_outlined),
                selectedIcon: Icon(Icons.restaurant_menu),
                label: 'Daftar Menu',
              ),
              NavigationDestination(
                icon: _cartIcon(vm, Icons.receipt_long_outlined),
                selectedIcon: _cartIcon(vm, Icons.receipt_long),
                label: 'Pesanan Saya',
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListenableBuilder(
              listenable: vm,
              builder: (context, _) => NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  const NavigationRailDestination(
                    icon: Icon(Icons.restaurant_menu_outlined),
                    selectedIcon: Icon(Icons.restaurant_menu),
                    label: Text('Daftar Menu'),
                  ),
                  NavigationRailDestination(
                    icon: _cartIcon(vm, Icons.receipt_long_outlined),
                    selectedIcon: _cartIcon(vm, Icons.receipt_long),
                    label: const Text('Pesanan Saya'),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _AppTopBar extends StatelessWidget {
  const _AppTopBar();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.storefront, color: cs.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NusaKantin',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleMedium?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Kantin Nusa Putra - Gedung Baru',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
