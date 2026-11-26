import 'package:flutter/foundation.dart';

import '../../data/repositories/eco_info_repository.dart';
import '../../domain/models/eco_info.dart';

/// ViewModel fitur buatan sendiri: Info Hijau (tips, promo, pengumuman).
class InfoViewModel extends ChangeNotifier {
  InfoViewModel({required EcoInfoRepository ecoInfoRepository})
      : _repository = ecoInfoRepository;

  /// Pilihan filter yang menampilkan semua info.
  static const String all = 'Semua';

  final EcoInfoRepository _repository;

  bool isLoading = false;
  String? error;

  List<EcoInfo> _infos = [];
  String _selectedCategory = all;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _infos = await _repository.getInfos();
    } catch (e) {
      error = 'Gagal memuat info. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<EcoInfo> get infos => _infos;
  String get selectedCategory => _selectedCategory;

  /// "Semua" + kategori yang ada di data, sesuai urutan kemunculan.
  List<String> get categories {
    final result = <String>[all];
    for (final i in _infos) {
      if (!result.contains(i.category)) result.add(i.category);
    }
    return result;
  }

  List<EcoInfo> get filteredInfos => _selectedCategory == all
      ? _infos
      : _infos.where((i) => i.category == _selectedCategory).toList();

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
