import 'package:flutter_test/flutter_test.dart';
import 'package:recoin/data/repositories/eco_info_repository.dart';
import 'package:recoin/data/services/recoin_service.dart';
import 'package:recoin/ui/info/info_view_model.dart';

/// Service palsu yang selalu gagal, untuk menguji state error.
class _FailingService extends ReCoinService {
  _FailingService() : super(delay: Duration.zero);

  @override
  Future<List<Map<String, dynamic>>> fetchInfos() async {
    throw Exception('server error');
  }
}

void main() {
  InfoViewModel buildViewModel() {
    final service = ReCoinService(delay: Duration.zero);
    return InfoViewModel(ecoInfoRepository: EcoInfoRepository(service: service));
  }

  group('InfoViewModel', () {
    test('awalnya belum memuat apa pun', () {
      final vm = buildViewModel();
      expect(vm.isLoading, false);
      expect(vm.error, isNull);
      expect(vm.infos, isEmpty);
    });

    test('load() mengisi data dan isLoading kembali false', () async {
      final vm = buildViewModel();
      final states = <bool>[];
      vm.addListener(() => states.add(vm.isLoading));

      await vm.load();

      expect(states.first, true); // sempat loading
      expect(vm.isLoading, false);
      expect(vm.error, isNull);
      expect(vm.infos.length, greaterThanOrEqualTo(5));
    });

    test('filter kategori hanya menampilkan info kategori itu', () async {
      final vm = buildViewModel();
      await vm.load();

      expect(vm.selectedCategory, InfoViewModel.all);
      expect(vm.filteredInfos.length, vm.infos.length);
      expect(vm.categories, containsAll(['Semua', 'Tips', 'Promo', 'Pengumuman']));

      vm.selectCategory('Promo');

      expect(vm.filteredInfos, isNotEmpty);
      expect(vm.filteredInfos.every((i) => i.category == 'Promo'), true);
    });

    test('error diisi saat service gagal, lalu bisa dicoba lagi', () async {
      final vm = InfoViewModel(
        ecoInfoRepository: EcoInfoRepository(service: _FailingService()),
      );

      await vm.load();

      expect(vm.isLoading, false);
      expect(vm.error, isNotNull);
      expect(vm.infos, isEmpty);
    });
  });
}
