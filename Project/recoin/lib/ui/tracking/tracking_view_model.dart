import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/pickup_request_repository.dart';
import '../../domain/models/pickup_request.dart';

enum TrackingStage { menunggu, menuju, tiba, selesai }

/// ViewModel pelacakan petugas (simulasi, tanpa GPS asli).
class TrackingViewModel extends ChangeNotifier {
  TrackingViewModel({
    required this.requestId,
    required PickupRequestRepository pickupRequestRepository,
    this.tick = const Duration(milliseconds: 250),
    this.tripDuration = const Duration(seconds: 20),
  }) : _repository = pickupRequestRepository {
    _repository.addListener(_sync);
  }

  final String requestId;
  final Duration tick;
  final Duration tripDuration;
  final PickupRequestRepository _repository;

  bool isLoading = false;
  String? error;
  PickupRequest? request;

  /// 0.0 (petugas berangkat) sampai 1.0 (tiba di alamat).
  double progress = 0;

  bool _started = false;
  Timer? _timer;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _repository.load();
      request = _repository.findById(requestId);
      if (request == null) {
        error = 'Data penjemputan tidak ditemukan.';
      } else if (request!.isDone) {
        progress = 1;
      }
    } catch (e) {
      error = 'Gagal memuat data pelacakan. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  TrackingStage get stage {
    if (request?.isDone ?? false) return TrackingStage.selesai;
    if (progress >= 1) return TrackingStage.tiba;
    if (_started) return TrackingStage.menuju;
    return TrackingStage.menunggu;
  }

  double get distanceKm => 1.2 * (1 - progress);
  int get etaMinutes => (12 * (1 - progress)).ceil();

  /// Simulasi: petugas berangkat dari lokasi awal.
  void startTrip() {
    if (_started || (request?.isDone ?? false)) return;
    _started = true;
    final step = tick.inMilliseconds / tripDuration.inMilliseconds;
    _timer = Timer.periodic(tick, (timer) {
      final next = progress + step;
      progress = next >= 1 ? 1.0 : next;
      if (progress >= 1) timer.cancel();
      notifyListeners();
    });
    notifyListeners();
  }

  /// Petugas tiba & menimbang: tandai selesai, saldo dan poin bertambah.
  void completePickup() {
    if (stage != TrackingStage.tiba) return;
    _repository.setDone(requestId, true);
  }

  void _sync() {
    request = _repository.findById(requestId);
    if (request?.isDone ?? false) progress = 1;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _repository.removeListener(_sync);
    super.dispose();
  }
}
