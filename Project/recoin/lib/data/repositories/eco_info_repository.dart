import '../../domain/models/eco_info.dart';
import '../services/recoin_service.dart';

/// Repository data informasi (tips, promo, pengumuman).
class EcoInfoRepository {
  EcoInfoRepository({required ReCoinService service}) : _service = service;

  final ReCoinService _service;
  List<EcoInfo>? _cache;

  Future<List<EcoInfo>> getInfos() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await _service.fetchInfos();
    final result = raw.map(EcoInfo.fromJson).toList();
    _cache = result;
    return result;
  }
}
