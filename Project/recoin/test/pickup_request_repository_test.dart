import 'package:flutter_test/flutter_test.dart';
import 'package:recoin/data/repositories/pickup_request_repository.dart';
import 'package:recoin/data/services/recoin_service.dart';
import 'package:recoin/domain/models/waste_type.dart';

void main() {
  PickupRequestRepository buildRepository() => PickupRequestRepository(
        service: ReCoinService(delay: Duration.zero),
      );

  group('PickupRequestRepository', () {
    test('load() mengisi data awal dan menghitung penghasilan yang selesai',
        () async {
      final repo = buildRepository();
      await repo.load();

      expect(repo.all.length, 6);
      expect(repo.pendingCount, 3);
      expect(repo.done.length, 3);
      // 4,5 kg x 3.500 + 8 kg x 2.200 + 2,1 kg x 9.000
      expect(repo.earnedBalance, 52250);
      expect(repo.earnedPoints, 522);
    });

    test('setDone() menambah saldo, poin dasar, dan bonus poin checklist',
        () async {
      final repo = buildRepository();
      await repo.load();
      var notified = 0;
      repo.addListener(() => notified++);

      // 3 kg x Rp3.500 = Rp10.500 -> 105 poin + 3 centang x 10 = 30 poin
      repo.setDone('RC-88231', true);

      expect(notified, 1);
      expect(repo.pendingCount, 2);
      expect(repo.findById('RC-88231')!.isDone, true);
      expect(repo.earnedBalance, 52250 + 10500);
      expect(repo.earnedPoints, 522 + 105 + 30);

      repo.setDone('RC-88231', false); // dikembalikan

      expect(repo.pendingCount, 3);
      expect(repo.earnedBalance, 52250);
      expect(repo.earnedPoints, 522);
    });

    test('create() menyimpan jumlah centang checklist sebagai bonus poin',
        () async {
      final repo = buildRepository();
      const type = WasteType(
        id: 'w1',
        name: 'Botol Plastik PET',
        description: 'Botol bersih',
        category: 'Plastik',
        pricePerKg: 3500,
        icon: 'bottle',
      );

      final created = await repo.create(
        wasteType: type,
        weightKg: 2,
        address: 'Jl. Contoh',
        slot: 'Besok, 10:00 - 12:00 WIB',
        checkedCount: 2,
      );

      expect(created.isDone, false);
      expect(created.checkedCount, 2);
      expect(created.bonusPoints, 20);
      expect(created.points, 70 + 20); // 2 kg x 3.500 = 7.000 -> 70 poin
      expect(repo.pending.first.id, created.id);
      expect(repo.pendingCount, 4);
      expect(repo.earnedBalance, 52250); // belum selesai, saldo tetap
    });

    test('create() tanpa centang tidak mendapat bonus poin', () async {
      final repo = buildRepository();
      const type = WasteType(
        id: 'w4',
        name: 'Kardus & Karton',
        description: 'Kardus',
        category: 'Kertas',
        pricePerKg: 2200,
        icon: 'box',
      );

      final created = await repo.create(
        wasteType: type,
        weightKg: 5,
        address: 'Jl. Contoh',
        slot: 'Besok, 10:00 - 12:00 WIB',
      );

      expect(created.bonusPoints, 0);
      expect(created.points, 110);
    });
  });
}
