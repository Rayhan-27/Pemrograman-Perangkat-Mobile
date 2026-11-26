import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/voucher.dart';
import '../../domain/models/withdrawal.dart';
import '../core/format.dart';
import '../core/icon_map.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'wallet_view_model.dart';

/// Tab 3: Saldo. Tarik saldo ke e-wallet atau tukar poin jadi voucher.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, required this.viewModel});

  final WalletViewModel viewModel;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  WalletViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const ReCoinTopBar(),
            const PageTitle(
              pill: 'Saldo & Poin Hijau',
              title: 'Saldo Kamu',
              subtitle:
                  'Tarik saldo ke e-wallet atau tukar poin hijau jadi voucher belanja.',
            ),
            StateView(
              isLoading: vm.isLoading,
              error: vm.error,
              onRetry: vm.load,
              child: Column(children: [
                _header(),
                _tabs(),
                if (vm.tabIndex == 0)
                  ..._ewalletTab()
                else
                  ..._voucherTab(),
              ]),
            ),
          ],
        );
      },
    );
  }

  // ===== Header saldo & poin =====
  Widget _header() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.deep],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withOpacity(.2),
              blurRadius: 24,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Saldo Tunai Digital',
                style: ts(12, c: AppColors.mintSoft)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(fmtRp(vm.balance),
                  style: ts(26, w: FontWeight.w800, c: Colors.white)),
            ),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.bolt, size: 14, color: AppColors.mint),
              const SizedBox(width: 2),
              Text('Bebas biaya admin',
                  style: ts(11, w: FontWeight.w600, c: AppColors.mint)),
            ]),
          ]),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(.1),
              borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Poin Hijau', style: ts(11, c: AppColors.mintSoft)),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(fmtNum(vm.points),
                  style: ts(22, w: FontWeight.w800, c: Colors.white)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('Poin', style: ts(12, c: AppColors.mintSoft)),
              ),
            ]),
            Row(children: [
              const Icon(Icons.eco_outlined,
                  size: 12, color: AppColors.mintSoft),
              const SizedBox(width: 4),
              Text('Tukar jadi voucher',
                  style: ts(11, c: AppColors.mintSoft)),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _tabs() {
    Widget seg(int i, IconData icon, String label) {
      final sel = vm.tabIndex == i;
      return Expanded(
        child: GestureDetector(
          onTap: () => vm.selectTab(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 44,
            decoration: BoxDecoration(
              color: sel ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: sel
                  ? [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 6)]
                  : null,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 18, color: sel ? AppColors.deep : AppColors.slate),
              const SizedBox(width: 8),
              Text(label,
                  style: ts(13,
                      w: FontWeight.w700,
                      c: sel ? AppColors.deep : AppColors.slate)),
            ]),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: AppColors.surfaceLow, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        seg(0, Icons.account_balance_wallet_outlined, 'Tarik E-Wallet'),
        seg(1, Icons.confirmation_number_outlined, 'Tukar Voucher'),
      ]),
    );
  }

  // ===== Tab 1: Tarik saldo ke e-wallet =====
  List<Widget> _ewalletTab() {
    final nominalCount = WalletViewModel.nominals.length + 1;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(children: [
          Text('Pilih Nominal Penarikan', style: ts(14, w: FontWeight.w700)),
          const Spacer(),
          Text('Min. ${fmtRp(vm.minWithdraw)}',
              style: ts(12, c: AppColors.slate)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(children: [
          for (int i = 0; i < nominalCount; i++) ...[
            Expanded(child: _nominalChip(i)),
            if (i < nominalCount - 1) const SizedBox(width: 8),
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(children: [
          Text('Tujuan Penarikan', style: ts(14, w: FontWeight.w700)),
          const Spacer(),
          const Icon(Icons.bolt, size: 14, color: AppColors.primary),
          Text('Instan',
              style: ts(12, w: FontWeight.w600, c: AppColors.primary)),
        ]),
      ),
      for (int i = 0; i < vm.destinations.length; i++) _destinationTile(i),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: PrimaryButton(
          'Tarik Saldo ${fmtRp(vm.amount)} Sekarang',
          icon: Icons.arrow_downward,
          onPressed: _confirmWithdraw,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text('Dana masuk instan & tanpa potongan ke dompet pilihanmu.',
            textAlign: TextAlign.center,
            style: ts(12, c: AppColors.slate)),
      ),
      const SizedBox(height: 20),
      SectionHeader(
        'Riwayat Penarikan',
        trailing: vm.withdrawals.length > 3
            ? TextButton(
                onPressed: _showAllWithdrawals,
                child: Text('Lihat Semua',
                    style: ts(12, w: FontWeight.w700, c: AppColors.primary)),
              )
            : null,
      ),
      if (vm.withdrawals.isEmpty)
        AppCard(
          color: AppColors.surfaceLow,
          child: Center(
              child: Text('Belum ada penarikan.',
                  style: ts(13, c: AppColors.slate))),
        )
      else
        for (final w in vm.withdrawals.take(3)) _withdrawalTile(w),
    ];
  }

  Widget _nominalChip(int i) {
    final selected = vm.nominalIndex == i;
    final isAll = i == WalletViewModel.nominals.length;
    return GestureDetector(
      onTap: () => vm.selectNominal(i),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: selected
                  ? AppColors.secondary
                  : AppColors.primary.withOpacity(.08)),
        ),
        alignment: Alignment.center,
        child: Text(isAll ? 'Semua' : fmtNum(WalletViewModel.nominals[i]),
            style: ts(14,
                w: selected ? FontWeight.w700 : FontWeight.w500,
                c: selected ? AppColors.deep : AppColors.text)),
      ),
    );
  }

  Widget _destinationTile(int i) {
    final d = vm.destinations[i];
    final selected = vm.destinationIndex == i;
    final linked = vm.isLinked(d);
    return GestureDetector(
      onTap: () {
        if (linked) {
          vm.selectDestination(i);
        } else {
          _showLinkDialog(d);
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(12),
        decoration: cardDeco(radius: 14).copyWith(
          border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(.08),
              width: selected ? 2 : 1),
          color: selected ? AppColors.mintTint.withOpacity(.5) : Colors.white,
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Color(d.color).withOpacity(.12),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(iconFor(d.icon), color: Color(d.color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(d.name, style: ts(15, w: FontWeight.w700)),
                if (d.requiresLink && linked) ...[
                  const SizedBox(width: 6),
                  Pill('Tersambung', bg: AppColors.mint, fg: AppColors.deep),
                ],
              ]),
              Text(
                  d.requiresLink && linked ? '0812-****-8890' : d.account,
                  style: ts(12, c: AppColors.slate)),
            ]),
          ),
          slatePill('Gratis'),
          const SizedBox(width: 10),
          Icon(selected ? Icons.check_circle : Icons.circle_outlined,
              color:
                  selected ? AppColors.primary : AppColors.slate.withOpacity(.4)),
        ]),
      ),
    );
  }

  Widget _withdrawalTile(Withdrawal w) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.south_west, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text('Tarik ke ${w.destination}',
                    overflow: TextOverflow.ellipsis,
                    style: ts(13, w: FontWeight.w600)),
              ),
              const SizedBox(width: 6),
              mintPill('Berhasil'),
            ]),
            Text('${fmtDateTime(w.date)} • #${w.id}',
                style: ts(11, c: AppColors.slate)),
          ]),
        ),
        Text('-${fmtRp(w.amount)}', style: ts(13, w: FontWeight.w800)),
      ]),
    );
  }

  void _showAllWithdrawals() {
    showSheet(
      context,
      SizedBox(
        height: 420,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Semua Riwayat Penarikan', style: ts(18, w: FontWeight.w700)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(children: [
              for (final w in vm.withdrawals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Tarik ${fmtRp(w.amount)} ke ${w.destination}',
                      style: ts(14, w: FontWeight.w600)),
                  subtitle: Text('${fmtDateTime(w.date)} • #${w.id}',
                      style: ts(12, c: AppColors.slate)),
                  trailing: mintPill('Berhasil'),
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  void _showLinkDialog(WithdrawDestination d) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Hubungkan ${d.name}', style: ts(17, w: FontWeight.w700)),
        content: Text(
            'ReCoin akan mengirim kode verifikasi ke nomor 0812-****-8890. Lanjutkan?',
            style: ts(13, c: AppColors.slate, h: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Batal', style: ts(13, c: AppColors.slate))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              vm.linkAccount(d);
              Navigator.pop(ctx);
              toast(context, '${d.name} berhasil dihubungkan');
            },
            child: Text('Hubungkan',
                style: ts(13, w: FontWeight.w700, c: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmWithdraw() {
    final d = vm.selectedDestination;
    final amt = vm.amount;
    if (d == null) return;
    if (amt < vm.minWithdraw) {
      toast(context,
          vm.messageFor(const WalletException(WalletError.belowMinimum)));
      return;
    }
    if (amt > vm.balance) {
      toast(context,
          vm.messageFor(const WalletException(WalletError.insufficientBalance)));
      return;
    }
    showSheet(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Konfirmasi Penarikan', style: ts(18, w: FontWeight.w700)),
        const SizedBox(height: 16),
        _row('Tujuan', d.name),
        _row('Nomor', d.requiresLink ? '0812-****-8890' : d.account),
        _row('Nominal', fmtRp(amt)),
        _row('Biaya admin', 'Rp 0'),
        const Divider(height: 24),
        _row('Total diterima', fmtRp(amt), bold: true),
        const SizedBox(height: 16),
        PrimaryButton('Konfirmasi & Tarik',
            icon: Icons.lock_outline, onPressed: _doWithdraw),
      ]),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: ts(13, c: AppColors.slate)),
          Text(value,
              style: ts(bold ? 17 : 13,
                  w: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  Future<void> _doWithdraw() async {
    Navigator.pop(context); // tutup sheet konfirmasi
    try {
      final w = await vm.withdraw();
      if (!mounted) return;
      _showWithdrawSuccess(w);
    } on WalletException catch (e) {
      if (!mounted) return;
      toast(context, vm.messageFor(e));
    }
  }

  void _showWithdrawSuccess(Withdrawal w) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
                color: AppColors.mintTint, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle,
                size: 40, color: AppColors.secondary),
          ),
          const SizedBox(height: 12),
          Text('Penarikan Berhasil', style: ts(18, w: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${fmtRp(w.amount)} sudah masuk ke ${w.destination} kamu.',
              textAlign: TextAlign.center,
              style: ts(13, c: AppColors.slate, h: 1.4)),
          const SizedBox(height: 16),
          PrimaryButton('Selesai', onPressed: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }

  // ===== Tab 2: Tukar poin jadi voucher =====
  List<Widget> _voucherTab() {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(children: [
          Text('Voucher Tersedia', style: ts(14, w: FontWeight.w700)),
          const Spacer(),
          Text('Poin kamu: ${fmtNum(vm.points)}',
              style: ts(12, w: FontWeight.w600, c: AppColors.primary)),
        ]),
      ),
      for (final v in vm.vouchers) _voucherTile(v),
      if (vm.myVouchers.isNotEmpty) ...[
        const SizedBox(height: 8),
        const SectionHeader('Voucher Saya'),
        for (final mv in vm.myVouchers) _myVoucherTile(mv),
      ],
    ];
  }

  Widget _voucherTile(Voucher v) {
    final ok = vm.canAfford(v);
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
              color: Color(v.color).withOpacity(.12),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(iconFor(v.icon), color: Color(v.color)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.brand, style: ts(12, c: AppColors.slate)),
            Text(v.title, style: ts(13, w: FontWeight.w700, h: 1.3)),
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.monetization_on_outlined,
                  size: 14, color: AppColors.tertiary),
              const SizedBox(width: 3),
              Text('${fmtNum(v.cost)} Poin',
                  style: ts(12, w: FontWeight.w700, c: AppColors.amberText)),
            ]),
          ]),
        ),
        SizedBox(
          height: 38,
          child: FilledButton(
            onPressed: ok ? () => _confirmRedeem(v) : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.surfaceLow,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Tukar',
                style: ts(12,
                    w: FontWeight.w700,
                    c: ok ? Colors.white : AppColors.slate.withOpacity(.6))),
          ),
        ),
      ]),
    );
  }

  Widget _myVoucherTile(RedeemedVoucher mv) {
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(12),
      onTap: () => _showCode(mv),
      child: Row(children: [
        Icon(iconFor(mv.voucher.icon), color: Color(mv.voucher.color)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(mv.voucher.title, style: ts(13, w: FontWeight.w600)),
            Text('Kode: ${mv.code}', style: ts(12, c: AppColors.slate)),
          ]),
        ),
        amberPill('Belum dipakai'),
      ]),
    );
  }

  void _confirmRedeem(Voucher v) {
    showSheet(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tukar Voucher?', style: ts(18, w: FontWeight.w700)),
        const SizedBox(height: 12),
        Text('${v.brand} • ${v.title}', style: ts(14, w: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(
            'Poin kamu akan berkurang ${fmtNum(v.cost)} (sisa ${fmtNum(vm.points - v.cost)} Poin).',
            style: ts(13, c: AppColors.slate, h: 1.4)),
        const SizedBox(height: 16),
        PrimaryButton('Ya, Tukar Sekarang', onPressed: () => _doRedeem(v)),
      ]),
    );
  }

  Future<void> _doRedeem(Voucher v) async {
    Navigator.pop(context); // tutup sheet konfirmasi
    try {
      final mv = await vm.redeem(v);
      if (!mounted) return;
      _showCode(mv);
    } on WalletException catch (e) {
      if (!mounted) return;
      toast(context, vm.messageFor(e));
    }
  }

  void _showCode(RedeemedVoucher mv) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(iconFor(mv.voucher.icon),
              size: 40, color: Color(mv.voucher.color)),
          const SizedBox(height: 8),
          Text(mv.voucher.title,
              textAlign: TextAlign.center, style: ts(15, w: FontWeight.w700)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(10)),
            child: Text(mv.code,
                style: ts(20, w: FontWeight.w800, c: AppColors.deep)
                    .copyWith(letterSpacing: 2)),
          ),
          const SizedBox(height: 14),
          PrimaryButton('Salin Kode', icon: Icons.copy, onPressed: () {
            Clipboard.setData(ClipboardData(text: mv.code));
            Navigator.pop(ctx);
            toast(context, 'Kode voucher disalin');
          }),
        ]),
      ),
    );
  }
}
