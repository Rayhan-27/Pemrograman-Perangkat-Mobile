import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/eco_info_repository.dart';
import '../../data/repositories/pickup_request_repository.dart';
import '../../data/repositories/waste_type_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../home/home_screen.dart';
import '../home/home_view_model.dart';
import '../info/info_screen.dart';
import '../info/info_view_model.dart';
import '../waste_list/waste_list_screen.dart';
import '../waste_list/waste_list_view_model.dart';
import '../wallet/wallet_screen.dart';
import '../wallet/wallet_view_model.dart';

/// Kerangka aplikasi: 4 halaman dalam satu NavigationBar
/// (Beranda, Jual Sampah, Saldo, Info Hijau).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  late final PickupRequestRepository _pickupRepository;
  late final HomeViewModel _homeViewModel;
  late final WasteListViewModel _wasteListViewModel;
  late final WalletViewModel _walletViewModel;
  late final InfoViewModel _infoViewModel;

  @override
  void initState() {
    super.initState();
    final wasteTypeRepository = context.read<WasteTypeRepository>();
    _pickupRepository = context.read<PickupRequestRepository>();
    final walletRepository = context.read<WalletRepository>();
    final ecoInfoRepository = context.read<EcoInfoRepository>();

    _homeViewModel = HomeViewModel(
      wasteTypeRepository: wasteTypeRepository,
      pickupRequestRepository: _pickupRepository,
      walletRepository: walletRepository,
    );
    _wasteListViewModel =
        WasteListViewModel(wasteTypeRepository: wasteTypeRepository);
    _walletViewModel = WalletViewModel(walletRepository: walletRepository);
    _infoViewModel = InfoViewModel(ecoInfoRepository: ecoInfoRepository);
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    _wasteListViewModel.dispose();
    _walletViewModel.dispose();
    _infoViewModel.dispose();
    super.dispose();
  }

  void _goToTab(int i) => setState(() => _index = i);

  /// Buka tab Saldo langsung di sub-tab Tarik E-Wallet (0) atau Tukar Voucher (1).
  void _openWallet(int subTab) {
    _walletViewModel.selectTab(subTab);
    _goToTab(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              viewModel: _homeViewModel,
              onGoToTab: _goToTab,
              onOpenWallet: _openWallet,
            ),
            WasteListScreen(viewModel: _wasteListViewModel),
            WalletScreen(viewModel: _walletViewModel),
            InfoScreen(viewModel: _infoViewModel),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        // Badge tab Beranda = jumlah penjemputan yang masih aktif.
        listenable: _pickupRepository,
        builder: (context, _) {
          final pending = _pickupRepository.pendingCount;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goToTab,
            destinations: [
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.home_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.home),
                ),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.recycling),
                selectedIcon: Icon(Icons.recycling),
                label: 'Jual Sampah',
              ),
              const NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'Saldo',
              ),
              const NavigationDestination(
                icon: Icon(Icons.tips_and_updates_outlined),
                selectedIcon: Icon(Icons.tips_and_updates),
                label: 'Info Hijau',
              ),
            ],
          );
        },
      ),
    );
  }
}
