import 'package:flutter_test/flutter_test.dart';
import 'package:recoin/data/repositories/pickup_request_repository.dart';
import 'package:recoin/data/repositories/wallet_repository.dart';
import 'package:recoin/data/services/recoin_service.dart';
import 'package:recoin/ui/wallet/wallet_view_model.dart';

/// Service palsu yang selalu gagal, untuk menguji state error.
class _FailingService extends ReCoinService {
  _FailingService() : super(delay: Duration.zero);

  @override
  Future<List<Map<String, dynamic>>> fetchVouchers() async {
    throw Exception('server error');
  }
}

void main() {
  WalletViewModel buildViewModel() {
    final service = ReCoinService(delay: Duration.zero);
    final pickup = PickupRequestRepository(service: service);
    return WalletViewModel(
      walletRepository:
          WalletRepository(service: service, pickupRepository: pickup),
    );
  }

  group('WalletViewModel', () {
    test('load() mengisi data dan isLoading kembali false', () async {
      final vm = buildViewModel();
      final states = <bool>[];
      vm.addListener(() => states.add(vm.isLoading));

      await vm.load();

      expect(states.first, true); // sempat loading
      expect(vm.isLoading, false);
      expect(vm.error, isNull);
      expect(vm.vouchers, isNotEmpty);
      expect(vm.destinations, isNotEmpty);
      expect(vm.balance, 124500);
      expect(vm.points, 1450);
    });

    test('nominal: pilihan cepat dan "Semua" = seluruh saldo', () async {
      final vm = buildViewModel();
      await vm.load();

      expect(vm.amount, 50000); // bawaan

      vm.selectNominal(0);
      expect(vm.amount, 25000);

      vm.selectNominal(WalletViewModel.nominals.length); // Semua
      expect(vm.isAllNominal, true);
      expect(vm.amount, 124500);
    });

    test('withdraw() memakai nominal & tujuan terpilih lalu reset nominal',
        () async {
      final vm = buildViewModel();
      await vm.load();
      vm.selectNominal(2); // 100.000
      vm.selectDestination(1); // OVO

      final w = await vm.withdraw();

      expect(w.destination, 'OVO');
      expect(w.amount, 100000);
      expect(vm.balance, 24500);
      expect(vm.nominalIndex, 1);
    });

    test('canAfford() mengikuti jumlah poin', () async {
      final vm = buildViewModel();
      await vm.load();

      expect(vm.canAfford(vm.vouchers.first), true); // 500 <= 1.450
      expect(vm.canAfford(vm.vouchers[1]), true); // 1.200 <= 1.450

      await vm.redeem(vm.vouchers[1]); // sisa 250

      expect(vm.canAfford(vm.vouchers.first), false);
    });

    test('linkAccount() menghubungkan lalu memilih akun tersebut', () async {
      final vm = buildViewModel();
      await vm.load();
      final linkAja = vm.destinations.firstWhere((d) => d.name == 'LinkAja');
      expect(vm.isLinked(linkAja), false);

      vm.linkAccount(linkAja);

      expect(vm.isLinked(linkAja), true);
      expect(vm.selectedDestination!.name, 'LinkAja');
    });

    test('messageFor() menjelaskan alasan penolakan', () async {
      final vm = buildViewModel();
      await vm.load();

      expect(vm.messageFor(const WalletException(WalletError.belowMinimum)),
          'Minimal penarikan Rp 20.000');
      expect(
          vm.messageFor(const WalletException(WalletError.insufficientPoints)),
          'Poin tidak cukup. Poin kamu 1.450');
    });

    test('error diisi saat service gagal', () async {
      final service = _FailingService();
      final pickup = PickupRequestRepository(service: service);
      final vm = WalletViewModel(
        walletRepository:
            WalletRepository(service: service, pickupRepository: pickup),
      );

      await vm.load();

      expect(vm.isLoading, false);
      expect(vm.error, isNotNull);
    });
  });
}
