import 'package:flutter/foundation.dart';

import '../../domain/models/voucher.dart';
import '../../domain/models/withdrawal.dart';
import '../services/recoin_service.dart';
import 'pickup_request_repository.dart';

/// Alasan sebuah transaksi wallet ditolak. Teksnya dibuat di ViewModel.
enum WalletError {
  belowMinimum,
  insufficientBalance,
  insufficientPoints,
  accountNotLinked,
}

class WalletException implements Exception {
  const WalletException(this.error);

  final WalletError error;

  @override
  String toString() => 'WalletException($error)';
}

/// Repository wallet: saldo, poin hijau, tarik saldo ke e-wallet, dan tukar
/// poin jadi voucher.
///
/// Saldo = saldo awal + hasil penjemputan selesai - penarikan.
/// Poin  = poin awal + poin penjemputan selesai (termasuk bonus checklist)
///         - poin yang dipakai menukar voucher.
/// Hasil penjemputan diambil dari [PickupRequestRepository], jadi saat
/// penjemputan selesai Saldo dan Beranda ikut berubah.
class WalletRepository extends ChangeNotifier {
  WalletRepository({
    required ReCoinService service,
    required PickupRequestRepository pickupRepository,
  })  : _service = service,
        _pickup = pickupRepository {
    _pickup.addListener(notifyListeners);
  }

  /// Saldo & poin sebelum riwayat di service dihitung. Saldo awal sudah
  /// memperhitungkan riwayat penarikan contoh dari service.
  static const int baseBalance = 122250;
  static const int basePoints = 928;

  /// Penarikan minimum.
  static const int minWithdraw = 20000;

  final ReCoinService _service;
  final PickupRequestRepository _pickup;

  List<Voucher> _vouchers = [];
  List<WithdrawDestination> _destinations = [];
  final List<Withdrawal> _withdrawals = [];
  final List<RedeemedVoucher> _redeemed = [];
  final Set<String> _linkedIds = {};
  Future<void>? _loading;
  int _seq = 1;

  /// Mengambil data dari service satu kali saja (aman dipanggil berkali-kali).
  Future<void> load() {
    return _loading ??= _fetch();
  }

  Future<void> _fetch() async {
    try {
      await Future.wait<void>([
        _service
            .fetchVouchers()
            .then((raw) => _vouchers = raw.map(Voucher.fromJson).toList()),
        _service.fetchWithdrawDestinations().then((raw) =>
            _destinations = raw.map(WithdrawDestination.fromJson).toList()),
        _service.fetchWithdrawals().then((raw) => _withdrawals
          ..clear()
          ..addAll(raw.map(Withdrawal.fromJson))),
        _pickup.load(),
      ]);
      notifyListeners();
    } catch (_) {
      _loading = null; // supaya bisa dicoba lagi
      rethrow;
    }
  }

  List<Voucher> get vouchers => List.unmodifiable(_vouchers);
  List<WithdrawDestination> get destinations =>
      List.unmodifiable(_destinations);

  /// Riwayat penarikan, terbaru di atas.
  List<Withdrawal> get withdrawals => List.unmodifiable(_withdrawals);

  /// Voucher yang sudah ditukar, terbaru di atas.
  List<RedeemedVoucher> get redeemedVouchers => List.unmodifiable(_redeemed);

  int get withdrawnTotal => _withdrawals.fold(0, (sum, w) => sum + w.amount);
  int get spentPoints => _redeemed.fold(0, (sum, v) => sum + v.voucher.cost);

  int get balance => baseBalance + _pickup.earnedBalance - withdrawnTotal;
  int get points => basePoints + _pickup.earnedPoints - spentPoints;

  bool isLinked(WithdrawDestination d) =>
      !d.requiresLink || _linkedIds.contains(d.id);

  /// Menghubungkan akun e-wallet yang butuh verifikasi (mis. LinkAja).
  void link(WithdrawDestination d) {
    _linkedIds.add(d.id);
    notifyListeners();
  }

  /// Menarik saldo ke [destination]. Melempar [WalletException] jika ditolak.
  Future<Withdrawal> withdraw({
    required WithdrawDestination destination,
    required int amount,
  }) async {
    await load();
    if (!isLinked(destination)) {
      throw const WalletException(WalletError.accountNotLinked);
    }
    if (amount < minWithdraw) {
      throw const WalletException(WalletError.belowMinimum);
    }
    if (amount > balance) {
      throw const WalletException(WalletError.insufficientBalance);
    }
    final withdrawal = Withdrawal(
      id: 'WD-${89300 + _seq++}',
      destination: destination.name,
      amount: amount,
      date: DateTime.now(),
    );
    _withdrawals.insert(0, withdrawal);
    notifyListeners();
    return withdrawal;
  }

  /// Menukar poin dengan [voucher]. Melempar [WalletException] jika poin kurang.
  Future<RedeemedVoucher> redeem(Voucher voucher) async {
    await load();
    if (points < voucher.cost) {
      throw const WalletException(WalletError.insufficientPoints);
    }
    final now = DateTime.now();
    final number =
        (now.millisecondsSinceEpoch + _seq++ * 7919) % 100000000;
    final redeemed = RedeemedVoucher(
      voucher: voucher,
      code: 'RC${number.toString().padLeft(8, '0')}',
      redeemedAt: now,
    );
    _redeemed.insert(0, redeemed);
    notifyListeners();
    return redeemed;
  }

  @override
  void dispose() {
    _pickup.removeListener(notifyListeners);
    super.dispose();
  }
}
