import 'package:flutter/foundation.dart';

import '../../domain/models/pickup_request.dart';
import '../../domain/models/waste_type.dart';
import '../services/recoin_service.dart';

/// Repository data aksi (permintaan penjemputan).
///
/// Dibuat sebagai ChangeNotifier supaya Beranda, badge tab, dan Saldo ikut
/// berubah saat permintaan baru dibuat atau penjemputan selesai.
/// Penghasilan (saldo & poin) dihitung dari permintaan yang sudah selesai;
/// pengurangannya (tarik saldo, tukar voucher) diurus WalletRepository.
class PickupRequestRepository extends ChangeNotifier {
  PickupRequestRepository({required ReCoinService service})
      : _service = service;

  final ReCoinService _service;
  final List<PickupRequest> _items = [];
  Future<void>? _loading;
  int _seq = 1;

  /// Mengambil data dari service satu kali saja (aman dipanggil berkali-kali).
  Future<void> load() {
    return _loading ??= _fetch();
  }

  Future<void> _fetch() async {
    try {
      final raw = await _service.fetchPickupRequests();
      _items
        ..clear()
        ..addAll(raw.map(PickupRequest.fromJson));
      notifyListeners();
    } catch (_) {
      _loading = null; // supaya bisa dicoba lagi
      rethrow;
    }
  }

  List<PickupRequest> get all => List.unmodifiable(_items);
  List<PickupRequest> get pending =>
      _items.where((r) => !r.isDone).toList(growable: false);
  List<PickupRequest> get done =>
      _items.where((r) => r.isDone).toList(growable: false);
  int get pendingCount => pending.length;

  /// Uang yang diperoleh dari penjemputan yang sudah selesai.
  int get earnedBalance => done.fold(0, (sum, r) => sum + r.total);

  /// Poin (dasar + bonus checklist) dari penjemputan yang sudah selesai.
  int get earnedPoints => done.fold(0, (sum, r) => sum + r.points);
  double get doneKg => done.fold(0.0, (sum, r) => sum + r.weightKg);
  double get co2Saved => done.fold(0.0, (sum, r) => sum + r.co2);

  PickupRequest? findById(String id) {
    for (final r in _items) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Membuat permintaan penjemputan baru (belum selesai).
  /// [checkedCount] = item checklist persiapan yang dicentang (bonus poin).
  Future<PickupRequest> create({
    required WasteType wasteType,
    required double weightKg,
    required String address,
    required String slot,
    int checkedCount = 0,
  }) async {
    await load();
    final request = PickupRequest(
      id: 'RC-${89300 + _seq++}',
      wasteName: wasteType.name,
      category: wasteType.category,
      weightKg: weightKg,
      pricePerKg: wasteType.pricePerKg,
      address: address,
      slot: slot,
      officer: 'Dadan Hidayat',
      isDone: false,
      checkedCount: checkedCount,
    );
    _items.insert(0, request);
    notifyListeners();
    return request;
  }

  void setDone(String id, bool value) {
    final index = _items.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(isDone: value);
    notifyListeners();
  }
}
