import 'package:flutter_test/flutter_test.dart';
import 'package:recoin/data/repositories/pickup_request_repository.dart';
import 'package:recoin/data/repositories/wallet_repository.dart';
import 'package:recoin/data/services/recoin_service.dart';

/// Mengembalikan alasan penolakan, atau null kalau aksi berhasil.
Future<WalletError?> errorOf(Future<void> Function() action) async {
  try {
    await action();
  } on WalletException catch (e) {
    return e.error;
  }
  return null;
}

void main() {
  late PickupRequestRepository pickup;
  late WalletRepository wallet;

  setUp(() {
    final service = ReCoinService(delay: Duration.zero);
    pickup = PickupRequestRepository(service: service);
    wallet = WalletRepository(service: service, pickupRepository: pickup);
  });

  group('WalletRepository', () {
    test('load() memuat voucher, tujuan, riwayat, dan menghitung saldo & poin',
        () async {
      await wallet.load();

      expect(wallet.vouchers.length, 6);
      expect(wallet.destinations.length, 6);
      expect(wallet.withdrawals.length, 1);
      expect(wallet.balance, 124500);
      expect(wallet.points, 1450);
    });

    test('penjemputan selesai menambah saldo, poin, dan bonus checklist',
        () async {
      await wallet.load();
      var notified = 0;
      wallet.addListener(() => notified++);

      pickup.setDone('RC-88231', true); // Rp10.500, 105 poin + 30 bonus

      expect(notified, 1);
      expect(wallet.balance, 124500 + 10500);
      expect(wallet.points, 1450 + 135);
    });

    test('withdraw() mengurangi saldo dan menambah riwayat', () async {
      await wallet.load();
      final gopay = wallet.destinations.first;

      final w = await wallet.withdraw(destination: gopay, amount: 50000);

      expect(w.destination, 'GoPay');
      expect(wallet.balance, 124500 - 50000);
      expect(wallet.withdrawals.length, 2);
      expect(wallet.withdrawals.first.id, w.id);
    });

    test('withdraw() menolak nominal di bawah minimum atau melebihi saldo',
        () async {
      await wallet.load();
      final gopay = wallet.destinations.first;

      expect(await errorOf(() => wallet.withdraw(destination: gopay, amount: 10000)),
          WalletError.belowMinimum);
      expect(
          await errorOf(
              () => wallet.withdraw(destination: gopay, amount: 999999)),
          WalletError.insufficientBalance);
      expect(wallet.balance, 124500); // tidak berubah
    });

    test('LinkAja harus dihubungkan dulu sebelum dipakai menarik saldo',
        () async {
      await wallet.load();
      final linkAja = wallet.destinations.firstWhere((d) => d.name == 'LinkAja');

      expect(wallet.isLinked(linkAja), false);
      expect(
          await errorOf(
              () => wallet.withdraw(destination: linkAja, amount: 25000)),
          WalletError.accountNotLinked);

      wallet.link(linkAja);

      expect(wallet.isLinked(linkAja), true);
      expect(
          await errorOf(
              () => wallet.withdraw(destination: linkAja, amount: 25000)),
          isNull);
      expect(wallet.balance, 124500 - 25000);
    });

    test('redeem() mengurangi poin dan menghasilkan kode voucher', () async {
      await wallet.load();
      final alfamart = wallet.vouchers.first; // 500 poin

      final mine = await wallet.redeem(alfamart);

      expect(mine.code.startsWith('RC'), true);
      expect(mine.code.length, 10);
      expect(wallet.points, 1450 - 500);
      expect(wallet.redeemedVouchers.length, 1);
      expect(wallet.balance, 124500); // saldo tidak terpengaruh
    });

    test('redeem() ditolak kalau poin tidak cukup', () async {
      await wallet.load();
      final indomaret = wallet.vouchers[1]; // 1.200 poin

      await wallet.redeem(indomaret); // poin 1.450 -> 250

      expect(await errorOf(() => wallet.redeem(indomaret)),
          WalletError.insufficientPoints);
      expect(wallet.points, 250);
      expect(wallet.redeemedVouchers.length, 1);
    });
  });
}
