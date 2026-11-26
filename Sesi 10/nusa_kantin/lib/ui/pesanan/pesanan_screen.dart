import 'package:flutter/material.dart';

import '../core/common_widgets.dart';
import '../core/format.dart';
import '../menu/menu_view_model.dart';

/// Halaman Pesanan: daftar menu yang dipesan + ringkasan harga.
/// - lebar < 700 : satu kolom (daftar di atas, ringkasan di bawah), bisa di-scroll.
/// - lebar >= 700: dua kolom (daftar kiri, ringkasan kanan) -> rapi di landscape.
class PesananScreen extends StatelessWidget {
  const PesananScreen({
    super.key,
    required this.viewModel,
    required this.onBrowseMenu,
  });

  final MenuViewModel viewModel;
  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.cartLines.isEmpty) {
          return _EmptyOrder(onBrowseMenu: onBrowseMenu);
        }

        final orderList = _OrderList(
          viewModel: viewModel,
          onBrowseMenu: onBrowseMenu,
        );
        final summary = _Summary(viewModel: viewModel);

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 8, 16),
                      child: orderList,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(8, 4, 16, 16),
                      child: summary,
                    ),
                  ),
                ],
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [orderList, const SizedBox(height: 16), summary],
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Kondisi kosong
// ---------------------------------------------------------------------------

class _EmptyOrder extends StatelessWidget {
  const _EmptyOrder({required this.onBrowseMenu});

  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: cs.outline),
            const SizedBox(height: 12),
            Text(
              'Belum ada pesanan',
              textAlign: TextAlign.center,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Yuk pilih menu favoritmu dulu.',
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('browse_menu'),
              onPressed: onBrowseMenu,
              child: const Text('Lihat Menu'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Daftar pesanan
// ---------------------------------------------------------------------------

class _OrderList extends StatelessWidget {
  const _OrderList({required this.viewModel, required this.onBrowseMenu});

  final MenuViewModel viewModel;
  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final vm = viewModel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Info tenant
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: cs.secondaryContainer,
                child: Icon(Icons.restaurant, color: cs.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kantin Bu Dewi · Stand 04',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Estimasi 10-15 menit (3 antrean di depanmu)',
                      style: tt.bodySmall?.copyWith(
                        color: cs.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Makan di tempat / bungkus
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppChoiceChip(
              key: const Key('order_dine_in'),
              label: 'Makan di Tempat',
              icon: Icons.table_restaurant,
              selected: vm.orderType == OrderType.dineIn,
              onSelected: () => vm.setOrderType(OrderType.dineIn),
            ),
            AppChoiceChip(
              key: const Key('order_take_away'),
              label: 'Bungkus',
              icon: Icons.takeout_dining,
              selected: vm.orderType == OrderType.takeAway,
              onSelected: () => vm.setOrderType(OrderType.takeAway),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Judul + hapus semua
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Pesanan Anda',
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  CategoryPill(label: '${vm.totalItems} Menu'),
                ],
              ),
              TextButton.icon(
                key: const Key('clear_all'),
                onPressed: vm.clearCart,
                style: TextButton.styleFrom(foregroundColor: cs.error),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Hapus Semua'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        for (final line in vm.cartLines) ...[
          _OrderLineCard(line: line, viewModel: vm),
          const SizedBox(height: 12),
        ],

        // Ajakan tambah menu
        AppCard(
          onTap: onBrowseMenu,
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: cs.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mau tambah cemilan atau minuman?',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Jelajahi menu lain di kantin',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderLineCard extends StatelessWidget {
  const _OrderLineCard({required this.line, required this.viewModel});

  final CartLine line;
  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final item = line.item;

    return AppCard(
      key: Key('order_line_${item.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: FoodThumb(kategori: item.kategori),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryPill(label: item.kategori),
                const SizedBox(height: 4),
                Text(
                  item.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${rupiah(item.harga)} / porsi',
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
                        rupiah(line.total),
                        style: tt.titleSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      QuantityStepper(
                        value: line.quantity,
                        onIncrement: () => viewModel.add(item),
                        onDecrement: () => viewModel.remove(item),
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

// ---------------------------------------------------------------------------
// Ringkasan & pembayaran
// ---------------------------------------------------------------------------

class _Summary extends StatelessWidget {
  const _Summary({required this.viewModel});

  final MenuViewModel viewModel;

  Future<void> _pay(BuildContext context) async {
    final vm = viewModel;
    final messenger = ScaffoldMessenger.of(context);
    final paid = await showDialog<bool>(
      context: context,
      builder: (_) => _PaymentDialog(total: vm.total, method: vm.paymentMethod),
    );
    if (paid == true) {
      vm.clearCart();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Pembayaran diterima! Pesanan diteruskan ke dapur.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final vm = viewModel;
    final active = vm.discount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Voucher
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active
                ? cs.secondaryContainer.withAlpha(140)
                : cs.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                active ? Icons.verified : Icons.local_offer_outlined,
                color: active ? cs.secondary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active ? 'Promo Mahasiswa UI Aktif' : 'Promo Mahasiswa UI',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      active
                          ? 'Voucher otomatis terpasang: hemat ${rupiah(vm.discount)}'
                          : 'Tambah ${rupiah(vm.remainingForDiscount)} lagi untuk hemat '
                              '${rupiah(MenuViewModel.discountAmount)}',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Metode pembayaran
        Text(
          'Metode Pembayaran',
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppChoiceChip(
              key: const Key('pay_qris'),
              label: 'QRIS Kilat',
              icon: Icons.qr_code_2,
              selected: vm.paymentMethod == PaymentMethod.qris,
              onSelected: () => vm.setPaymentMethod(PaymentMethod.qris),
            ),
            AppChoiceChip(
              key: const Key('pay_saldo'),
              label: 'Saldo Kantin (${rupiah(MenuViewModel.saldoKantin)})',
              icon: Icons.account_balance_wallet_outlined,
              selected: vm.paymentMethod == PaymentMethod.saldo,
              onSelected: () => vm.setPaymentMethod(PaymentMethod.saldo),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Rincian
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.receipt, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Rincian Pembayaran',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _PriceRow(
                label: 'Subtotal Pesanan (${vm.totalItems} menu)',
                value: rupiah(vm.subtotal),
              ),
              const SizedBox(height: 8),
              _PriceRow(
                label: 'Diskon Mahasiswa UI',
                value: rupiah(-vm.discount),
                color: cs.secondary,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Akhir',
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Termasuk pajak & layanan',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    rupiah(vm.total),
                    key: const Key('total_akhir'),
                    style: tt.titleLarge?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!vm.canPay) ...[
                Text(
                  'Saldo kantin tidak cukup, pilih QRIS.',
                  style: tt.bodySmall?.copyWith(color: cs.error),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                key: const Key('pay_button'),
                onPressed: vm.canPay ? () => _pay(context) : null,
                icon: Icon(
                  vm.paymentMethod == PaymentMethod.qris
                      ? Icons.qr_code_scanner
                      : Icons.account_balance_wallet,
                ),
                label: Text(
                  vm.paymentMethod == PaymentMethod.qris
                      ? 'Bayar Sekarang (QRIS)'
                      : 'Bayar dengan Saldo Kantin',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Info pengambilan
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.timer_outlined, color: cs.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengambilan Cepat',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Tunjukkan nomor antrean digital di kasir Stand 04 setelah pembayaran sukses.',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: tt.bodyMedium?.copyWith(color: color)),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: tt.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PaymentDialog extends StatelessWidget {
  const _PaymentDialog({required this.total, required this.method});

  final int total;
  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isQris = method == PaymentMethod.qris;

    return AlertDialog(
      scrollable: true,
      title: Text(isQris ? 'Pindai QRIS' : 'Konfirmasi Saldo Kantin'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isQris) ...[
            Icon(Icons.qr_code_2, size: 160, color: cs.onSurface),
            const SizedBox(height: 8),
            Text(
              'Buka GoPay, OVO, Dana, ShopeePay, atau BCA Mobile untuk membayar.',
              textAlign: TextAlign.center,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
          ],
          Text('Jumlah pembayaran', style: tt.bodySmall),
          Text(
            rupiah(total),
            style: tt.headlineSmall?.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('confirm_payment'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Cek Status Pembayaran'),
        ),
      ],
    );
  }
}
