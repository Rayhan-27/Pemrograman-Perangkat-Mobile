import 'package:flutter/material.dart';

import '../../domain/models/pickup_request.dart';
import '../../domain/models/prep_checklist.dart';
import '../../domain/models/waste_type.dart';
import '../core/app_user.dart';
import '../core/format.dart';
import '../core/icon_map.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../tracking/tracking_screen.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.onGoToTab,
    required this.onOpenWallet,
  });

  final HomeViewModel viewModel;

  /// Pindah tab di AppShell (1 = Jual Sampah, 2 = Saldo, 3 = Info).
  final ValueChanged<int> onGoToTab;

  /// Buka tab Saldo di sub-tab tertentu (0 = Tarik E-Wallet, 1 = Tukar Voucher).
  final ValueChanged<int> onOpenWallet;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const ReCoinTopBar(),
            _greeting(),
            _balanceCard(vm),
            SectionHeader(
              'Harga Sampah Hari Ini',
              trailing: slatePill('Per Kg'),
            ),
            StateView(
              isLoading: vm.isLoading,
              error: vm.error,
              onRetry: vm.load,
              child: Column(children: [
                _categoryChips(vm),
                _priceCard(vm),
                SectionHeader(
                  'Penjemputan Belum Selesai',
                  trailing: amberPill('${vm.pendingRequests.length} aktif'),
                ),
                if (vm.pendingRequests.isEmpty)
                  _emptyPickup()
                else
                  for (final r in vm.pendingRequests) _pickupCard(context, r),
                _statsCard(vm),
              ]),
            ),
          ],
        );
      },
    );
  }

  Widget _greeting() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Halo, ${AppUser.name} 👋',
                style: ts(24, w: FontWeight.w700, h: 1.3)),
            const SizedBox(height: 6),
            mintPill('Pahlawan Lingkungan • Level ${AppUser.level}',
                icon: Icons.eco_outlined),
          ]),
        ),
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.mintSoft,
          child: Text(AppUser.initial,
              style: ts(26, w: FontWeight.w800, c: AppColors.deep)),
        ),
      ]),
    );
  }

  Widget _balanceCard(HomeViewModel vm) {
    return AppCard(
      child: Column(children: [
        Row(children: [
          Expanded(
            child: _miniBox(Icons.account_balance_wallet_outlined,
                'Saldo Aktif', fmtRp(vm.balance), null, 'Tarik ke e-wallet',
                () => widget.onOpenWallet(0)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _miniBox(Icons.stars_outlined, 'Poin Hijau',
                fmtNum(vm.points), 'Poin', 'Tukar jadi voucher',
                () => widget.onOpenWallet(1)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _action(Icons.add_circle_outline, 'Jual Sampah', true,
                  () => widget.onGoToTab(1))),
          const SizedBox(width: 8),
          Expanded(
              child: _action(Icons.account_balance_wallet_outlined, 'Saldo',
                  false, () => widget.onGoToTab(2))),
          const SizedBox(width: 8),
          Expanded(
              child: _action(Icons.tips_and_updates_outlined, 'Info Hijau',
                  false, () => widget.onGoToTab(3))),
        ]),
      ]),
    );
  }

  Widget _miniBox(IconData icon, String label, String value, String? unit,
      String caption, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 16, color: AppColors.slate),
            const SizedBox(width: 6),
            Flexible(
                child: Text(label,
                    style: ts(12, w: FontWeight.w600, c: AppColors.slate))),
          ]),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(value,
                  style: ts(22, w: FontWeight.w800, c: AppColors.deep)),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(unit, style: ts(12, c: AppColors.slate)),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 4),
          Text(caption, style: ts(11, c: AppColors.slate)),
        ]),
      ),
    );
  }

  Widget _action(IconData icon, String label, bool filled, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: filled ? Colors.white : AppColors.primary, size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: ts(12,
                  w: FontWeight.w700,
                  c: filled ? Colors.white : AppColors.text)),
        ]),
      ),
    );
  }

  Widget _categoryChips(HomeViewModel vm) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: vm.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = vm.categories[i];
          final selected = c == vm.selectedCategory;
          return ChoiceChip(
            label: Text(c,
                style: ts(12,
                    w: FontWeight.w700,
                    c: selected ? Colors.white : AppColors.slate)),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surfaceLow,
            onSelected: (_) => vm.selectCategory(c),
          );
        },
      ),
    );
  }

  Widget _priceCard(HomeViewModel vm) {
    final items = vm.wasteOfSelectedCategory;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          _priceRow(items[i]),
        ],
      ]),
    );
  }

  Widget _priceRow(WasteType w) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: AppColors.mintTint, borderRadius: BorderRadius.circular(10)),
          child: Icon(iconFor(w.icon), color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(w.name, style: ts(14, w: FontWeight.w600)),
            Text(w.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(11, c: AppColors.slate)),
          ]),
        ),
        const SizedBox(width: 8),
        Text('${fmtRp(w.pricePerKg)}/kg',
            style: ts(13, w: FontWeight.w700, c: AppColors.primary)),
      ]),
    );
  }

  Widget _emptyPickup() {
    return AppCard(
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(14)),
          child:
              const Icon(Icons.local_shipping_outlined, color: AppColors.slate),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Semua penjemputan selesai',
                style: ts(14, w: FontWeight.w700)),
            Text('Jual sampah lagi di tab Jual Sampah.',
                style: ts(12, c: AppColors.slate)),
          ]),
        ),
        TextButton(
          onPressed: () => widget.onGoToTab(1),
          child: Text('Jual',
              style: ts(13, w: FontWeight.w700, c: AppColors.primary)),
        ),
      ]),
    );
  }

  Widget _pickupCard(BuildContext context, PickupRequest r) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: AppColors.mint.withOpacity(.6),
                borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.local_shipping, color: AppColors.deep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${r.wasteName} • ${fmtKg(r.weightKg)} Kg',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(14, w: FontWeight.w700)),
              Text(r.slot, style: ts(12, c: AppColors.slate)),
              if (r.checkedCount > 0)
                Text(
                    'Checklist ${r.checkedCount}/${prepChecklistFor(r.category).length} • +${r.bonusPoints} Poin bonus',
                    style: ts(11, w: FontWeight.w600, c: AppColors.amberText)),
            ]),
          ),
          Text('+${fmtRp(r.total)}',
              style: ts(13, w: FontWeight.w800, c: AppColors.primary)),
        ]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.deep,
                child: Icon(Icons.person, color: Colors.white, size: 16)),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Petugas: ${r.officer}',
                  style: ts(12, w: FontWeight.w600)),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => TrackingScreen(requestId: r.id)),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deep,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.navigation_outlined, size: 16),
              label: Text('Lacak',
                  style: ts(12, w: FontWeight.w700, c: Colors.white)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _statsCard(HomeViewModel vm) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(children: [
        Expanded(
          child: _stat(Icons.scale, AppColors.surfaceLow,
              '${fmtKg(double.parse(vm.doneKg.toStringAsFixed(1)))} Kg',
              'Sampah Terkumpul'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _stat(Icons.cloud_outlined, AppColors.mint.withOpacity(.5),
              '${vm.co2Saved.toStringAsFixed(1)} Kg', 'CO₂ Dicegah'),
        ),
      ]),
    );
  }

  Widget _stat(IconData icon, Color bg, String value, String label) {
    return Row(children: [
      Container(
        width: 40,
        height: 40,
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.deep, size: 22),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: ts(18, w: FontWeight.w800))),
          Text(label, style: ts(11, c: AppColors.slate)),
        ]),
      ),
    ]);
  }
}
