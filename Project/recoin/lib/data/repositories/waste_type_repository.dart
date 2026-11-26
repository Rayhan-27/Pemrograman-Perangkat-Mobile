import '../../domain/models/waste_type.dart';
import '../services/recoin_service.dart';

/// Repository data utama (jenis sampah). Hasil di-cache setelah berhasil diambil.
class WasteTypeRepository {
  WasteTypeRepository({required ReCoinService service}) : _service = service;

  final ReCoinService _service;
  List<WasteType>? _cache;

  Future<List<WasteType>> getWasteTypes() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await _service.fetchWasteTypes();
    final result = raw.map(WasteType.fromJson).toList();
    _cache = result;
    return result;
  }
}
