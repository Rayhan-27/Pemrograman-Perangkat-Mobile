import 'package:flutter/foundation.dart';

import '../../data/repositories/pickup_request_repository.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../data/repositories/waste_type_repository.dart';
import '../../domain/models/pickup_request.dart';
import '../../domain/models/waste_type.dart';

/// ViewModel Beranda: menggabungkan data dari tiga repository, yaitu jenis
/// sampah (data utama), penjemputan belum selesai (data aksi), dan saldo/poin
/// (wallet).
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required WasteTypeRepository wasteTypeRepository,
    required PickupRequestRepository pickupRequestRepository,
    required WalletRepository walletRepository,
  })  : _wasteTypeRepository = wasteTypeRepository,
        _pickupRepository = pickupRequestRepository,
        _walletRepository = walletRepository {
    // Saat penjemputan dibuat/selesai atau saldo/poin berubah (tarik saldo,
    // tukar voucher), Beranda ikut diperbarui.
    _pickupRepository.addListener(notifyListeners);
    _walletRepository.addListener(notifyListeners);
  }

  final WasteTypeRepository _wasteTypeRepository;
  final PickupRequestRepository _pickupRepository;
  final WalletRepository _walletRepository;

  bool isLoading = false;
  String? error;

  List<WasteType> _wasteTypes = [];
  String? _selectedCategory;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await Future.wait<void>([
        _wasteTypeRepository.getWasteTypes().then((v) => _wasteTypes = v),
        _pickupRepository.load(),
        _walletRepository.load(),
      ]);
    } catch (e) {
      error = 'Gagal memuat data Beranda. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ----- data utama: harga sampah per kategori terpilih -----
  List<String> get categories {
    final result = <String>[];
    for (final w in _wasteTypes) {
      if (!result.contains(w.category)) result.add(w.category);
    }
    return result;
  }

  String get selectedCategory =>
      _selectedCategory ?? (categories.isEmpty ? '' : categories.first);

  List<WasteType> get wasteOfSelectedCategory =>
      _wasteTypes.where((w) => w.category == selectedCategory).toList();

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ----- data aksi: penjemputan yang belum selesai -----
  List<PickupRequest> get pendingRequests => _pickupRepository.pending;
  int get balance => _walletRepository.balance;
  int get points => _walletRepository.points;
  double get doneKg => _pickupRepository.doneKg;
  double get co2Saved => _pickupRepository.co2Saved;

  @override
  void dispose() {
    _pickupRepository.removeListener(notifyListeners);
    _walletRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
