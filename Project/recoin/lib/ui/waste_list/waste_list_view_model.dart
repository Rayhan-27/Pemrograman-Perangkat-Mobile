import 'package:flutter/foundation.dart';

import '../../data/repositories/waste_type_repository.dart';
import '../../domain/models/waste_type.dart';

/// ViewModel halaman daftar jenis sampah per kategori.
class WasteListViewModel extends ChangeNotifier {
  WasteListViewModel({required WasteTypeRepository wasteTypeRepository})
      : _repository = wasteTypeRepository;

  final WasteTypeRepository _repository;

  bool isLoading = false;
  String? error;

  List<WasteType> _wasteTypes = [];
  String? _selectedCategory;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _wasteTypes = await _repository.getWasteTypes();
    } catch (e) {
      error = 'Gagal memuat daftar sampah. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<String> get categories {
    final result = <String>[];
    for (final w in _wasteTypes) {
      if (!result.contains(w.category)) result.add(w.category);
    }
    return result;
  }

  String get selectedCategory =>
      _selectedCategory ?? (categories.isEmpty ? '' : categories.first);

  List<WasteType> get items =>
      _wasteTypes.where((w) => w.category == selectedCategory).toList();

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
