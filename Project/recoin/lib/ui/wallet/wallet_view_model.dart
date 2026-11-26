import 'package:flutter/foundation.dart';

import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/voucher.dart';
import '../../domain/models/withdrawal.dart';
import '../core/format.dart';

/// ViewModel tab Saldo: tarik saldo ke e-wallet dan tukar poin jadi voucher.
class WalletViewModel extends ChangeNotifier {
  WalletViewModel({required WalletRepository walletRepository})
      : _repository = walletRepository {
    _repository.addListener(notifyListeners);
  }

  /// Pilihan nominal cepat. Pilihan setelahnya ("Semua") = seluruh saldo.
  static const List<int> nominals = [25000, 50000, 100000];

  final WalletRepository _repository;

  bool isLoading = false;
  String? error;

  /// 0 = Tarik E-Wallet, 1 = Tukar Voucher.
  int tabIndex = 0;
  int nominalIndex = 1;
  int destinationIndex = 0;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _repository.load();
    } catch (e) {
      error = 'Gagal memuat saldo. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ----- data dari repository -----
  int get balance => _repository.balance;
  int get points => _repository.points;
  int get minWithdraw => WalletRepository.minWithdraw;
  List<WithdrawDestination> get destinations => _repository.destinations;
  List<Withdrawal> get withdrawals => _repository.withdrawals;
  List<Voucher> get vouchers => _repository.vouchers;
  List<RedeemedVoucher> get myVouchers => _repository.redeemedVouchers;

  bool isLinked(WithdrawDestination d) => _repository.isLinked(d);
  bool canAfford(Voucher v) => points >= v.cost;

  // ----- pilihan di layar -----
  bool get isAllNominal => nominalIndex == nominals.length;

  int get amount => isAllNominal ? balance : nominals[nominalIndex];

  WithdrawDestination? get selectedDestination =>
      destinationIndex < destinations.length
          ? destinations[destinationIndex]
          : null;

  void selectTab(int i) {
    tabIndex = i;
    notifyListeners();
  }

  void selectNominal(int i) {
    nominalIndex = i;
    notifyListeners();
  }

  void selectDestination(int i) {
    destinationIndex = i;
    notifyListeners();
  }

  // ----- aksi -----
  Future<Withdrawal> withdraw() async {
    final destination = selectedDestination;
    if (destination == null) {
      throw const WalletException(WalletError.accountNotLinked);
    }
    final result =
        await _repository.withdraw(destination: destination, amount: amount);
    nominalIndex = 1; // kembali ke nominal bawaan
    notifyListeners();
    return result;
  }

  Future<RedeemedVoucher> redeem(Voucher voucher) =>
      _repository.redeem(voucher);

  /// Menghubungkan akun lalu langsung memilihnya sebagai tujuan.
  void linkAccount(WithdrawDestination d) {
    _repository.link(d);
    final i = destinations.indexWhere((x) => x.id == d.id);
    if (i != -1) destinationIndex = i;
    notifyListeners();
  }

  /// Teks untuk pengguna dari sebuah penolakan transaksi.
  String messageFor(WalletException e) {
    switch (e.error) {
      case WalletError.belowMinimum:
        return 'Minimal penarikan ${fmtRp(minWithdraw)}';
      case WalletError.insufficientBalance:
        return 'Saldo tidak cukup. Saldo kamu ${fmtRp(balance)}';
      case WalletError.insufficientPoints:
        return 'Poin tidak cukup. Poin kamu ${fmtNum(points)}';
      case WalletError.accountNotLinked:
        return 'Hubungkan akun terlebih dahulu';
    }
  }

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
