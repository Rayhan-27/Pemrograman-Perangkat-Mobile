import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/eco_info_repository.dart';
import '../data/repositories/pickup_request_repository.dart';
import '../data/repositories/waste_type_repository.dart';
import '../data/repositories/wallet_repository.dart';
import '../data/services/recoin_service.dart';

/// Daftar Service dan Repository yang disediakan ke seluruh aplikasi.
List<SingleChildWidget> get providers => [
      Provider<ReCoinService>(create: (_) => ReCoinService()),
      Provider<WasteTypeRepository>(
        create: (context) =>
            WasteTypeRepository(service: context.read<ReCoinService>()),
      ),
      // Data aksi: ChangeNotifier supaya Beranda, badge tab & Saldo ikut berubah.
      ChangeNotifierProvider<PickupRequestRepository>(
        create: (context) =>
            PickupRequestRepository(service: context.read<ReCoinService>()),
      ),
      // Wallet: saldo & poin (hasil penjemputan - penarikan - voucher).
      ChangeNotifierProvider<WalletRepository>(
        create: (context) => WalletRepository(
          service: context.read<ReCoinService>(),
          pickupRepository: context.read<PickupRequestRepository>(),
        ),
      ),
      Provider<EcoInfoRepository>(
        create: (context) =>
            EcoInfoRepository(service: context.read<ReCoinService>()),
      ),
    ];

/// Membungkus [child] dengan semua dependency.
Widget withDependencies({required Widget child}) {
  return MultiProvider(providers: providers, child: child);
}
