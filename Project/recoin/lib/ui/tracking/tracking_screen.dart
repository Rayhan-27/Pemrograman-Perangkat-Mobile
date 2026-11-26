import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/pickup_request_repository.dart';
import '../../domain/models/pickup_request.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'tracking_view_model.dart';

/// Pelacakan petugas (simulasi). Dibuka dari Beranda.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late final TrackingViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TrackingViewModel(
      requestId: widget.requestId,
      pickupRequestRepository: context.read<PickupRequestRepository>(),
    );
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _complete() {
    final r = _viewModel.request;
    _viewModel.completePickup();
    if (r != null) {
      toast(context, 'Penjemputan selesai! +${fmtRp(r.total)} & +${r.points} Poin masuk');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Lacak Petugas', style: ts(17, w: FontWeight.w700)),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final vm = _viewModel;
          final r = vm.request;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              StateView(
                isLoading: vm.isLoading,
                error: vm.error,
                onRetry: vm.load,
                child: r == null
                    ? const SizedBox.shrink()
                    : Column(children: [
                        _map(vm),
                        _statusCard(vm, r),
                        _stepper(vm),
                        _officerCard(context, r),
                        _detailCard(r),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _actionButton(vm),
                        ),
                      ]),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _actionButton(TrackingViewModel vm) {
    switch (vm.stage) {
      case TrackingStage.menunggu:
        return PrimaryButton('Simulasi: Petugas Berangkat',
            icon: Icons.play_arrow_rounded, onPressed: vm.startTrip);
      case TrackingStage.menuju:
        return const PrimaryButton('Petugas sedang menuju lokasi...');
      case TrackingStage.tiba:
        return PrimaryButton('Petugas Tiba & Timbang: Tandai Selesai',
            icon: Icons.check_circle_outline, onPressed: _complete);
      case TrackingStage.selesai:
        return PrimaryButton('Kembali', onPressed: () => Navigator.pop(context));
    }
  }

  Widget _map(TrackingViewModel vm) {
    final stage = vm.stage;
    final label = stage == TrackingStage.selesai
        ? 'Penjemputan selesai'
        : stage == TrackingStage.tiba
            ? 'Petugas telah tiba'
            : stage == TrackingStage.menunggu
                ? 'Menunggu petugas berangkat'
                : 'Petugas berjarak ${vm.distanceKm.toStringAsFixed(1)} Km (±${vm.etaMinutes} Menit)';
    return Container(
      height: 240,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: cardDeco(),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _MapPainter(vm.progress))),
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: AppColors.deep, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.navigation, size: 14, color: AppColors.mint),
              const SizedBox(width: 6),
              Text(label, style: ts(11, w: FontWeight.w600, c: Colors.white)),
            ]),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: AppColors.mint, borderRadius: BorderRadius.circular(6)),
            child: Text('Simulasi',
                style: ts(10, w: FontWeight.w700, c: AppColors.deep)),
          ),
        ),
      ]),
    );
  }

  Widget _statusCard(TrackingViewModel vm, PickupRequest r) {
    final done = vm.stage == TrackingStage.selesai;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            done
                ? mintPill('Selesai', icon: Icons.done_all)
                : amberPill('Belum Selesai', icon: Icons.schedule),
            const SizedBox(height: 8),
            Text('Jadwal Penjemputan', style: ts(11, c: AppColors.slate)),
            Text(r.slot, style: ts(15, w: FontWeight.w700)),
          ]),
        ),
        Text('#${r.id}', style: ts(12, c: AppColors.slate)),
      ]),
    );
  }

  Widget _stepper(TrackingViewModel vm) {
    const labels = ['Dijadwalkan', 'Menuju Lokasi', 'Penimbangan', 'Selesai'];
    final step = vm.stage.index;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(children: [
        for (int i = 0; i < labels.length; i++)
          Expanded(
            child: Column(children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: i <= step ? AppColors.primary : AppColors.surfaceLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  i < step || (i == 3 && step == 3) ? Icons.check : Icons.circle,
                  size: i <= step ? 16 : 8,
                  color: i <= step ? Colors.white : AppColors.slate.withOpacity(.4),
                ),
              ),
              const SizedBox(height: 6),
              Text(labels[i],
                  textAlign: TextAlign.center,
                  style: ts(10,
                      w: i == step ? FontWeight.w800 : FontWeight.w500,
                      c: i <= step ? AppColors.deep : AppColors.slate)),
            ]),
          ),
      ]),
    );
  }

  Widget _officerCard(BuildContext context, PickupRequest r) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        const CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.deep,
            child: Icon(Icons.person, color: Colors.white, size: 28)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.officer, style: ts(15, w: FontWeight.w700)),
            Row(children: [
              const Icon(Icons.star, size: 14, color: AppColors.tertiary),
              Text(' 4.9 • Armada #B-04', style: ts(12, c: AppColors.slate)),
            ]),
          ]),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: AppColors.mint),
          onPressed: () => toast(context, 'Memanggil ${r.officer}... (simulasi)'),
          icon: const Icon(Icons.call, color: AppColors.deep, size: 20),
        ),
      ]),
    );
  }

  Widget _detailCard(PickupRequest r) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Alamat Penjemputan', style: ts(11, c: AppColors.slate)),
        const SizedBox(height: 2),
        Text(r.address, style: ts(13, w: FontWeight.w600, h: 1.4)),
        const Divider(height: 24),
        Text('Rincian Sampah', style: ts(11, c: AppColors.slate)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(r.wasteName, style: ts(13))),
          Text('${fmtKg(r.weightKg)} Kg', style: ts(13, w: FontWeight.w700)),
        ]),
        const Divider(height: 24),
        Row(children: [
          Text('Estimasi diterima', style: ts(12, c: AppColors.slate)),
          const Spacer(),
          Text(fmtRp(r.total),
              style: ts(15, w: FontWeight.w800, c: AppColors.primary)),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          Text('Bonus poin', style: ts(12, c: AppColors.slate)),
          const Spacer(),
          Text('+${r.points} Poin',
              style: ts(13, w: FontWeight.w700, c: AppColors.amberText)),
        ]),
      ]),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.t);

  final double t;

  static const pts = [
    Offset(.12, .84),
    Offset(.12, .56),
    Offset(.46, .56),
    Offset(.46, .26),
    Offset(.84, .26),
  ];

  Offset _scale(Offset p, Size s) => Offset(p.dx * s.width, p.dy * s.height);

  /// Titik-titik rute sampai posisi petugas pada progres [t].
  List<Offset> _partial(double t) {
    final segs = <double>[];
    double total = 0;
    for (int i = 0; i < pts.length - 1; i++) {
      final d = (pts[i + 1] - pts[i]).distance;
      segs.add(d);
      total += d;
    }
    double target = t * total;
    final out = <Offset>[pts[0]];
    for (int i = 0; i < segs.length; i++) {
      if (target >= segs[i]) {
        out.add(pts[i + 1]);
        target -= segs[i];
      } else {
        out.add(Offset.lerp(pts[i], pts[i + 1], target / segs[i])!);
        return out;
      }
    }
    return out;
  }

  Path _path(List<Offset> points, Size size) {
    final first = _scale(points.first, size);
    final path = Path()..moveTo(first.dx, first.dy);
    for (final p in points.skip(1)) {
      final s = _scale(p, size);
      path.lineTo(s.dx, s.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE3F1E9));

    // blok bangunan & jalan
    final block = Paint()..color = const Color(0xFFD3E8DB);
    for (double x = 0; x < 1; x += .34) {
      for (double y = 0; y < 1; y += .30) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH((x + .03) * size.width, (y + .03) * size.height,
                  .28 * size.width, .24 * size.height),
              const Radius.circular(8)),
          block,
        );
      }
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (final y in [.28, .56, .86]) {
      canvas.drawLine(
          Offset(0, y * size.height), Offset(size.width, y * size.height), road);
    }
    for (final x in [.12, .46, .84]) {
      canvas.drawLine(
          Offset(x * size.width, 0), Offset(x * size.width, size.height), road);
    }

    // rute penuh
    canvas.drawPath(
      _path(pts, size),
      Paint()
        ..color = AppColors.mintSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // rute yang sudah dilalui
    final part = _partial(t);
    canvas.drawPath(
      _path(part, size),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // tujuan (rumah pengguna)
    final dest = _scale(pts.last, size);
    canvas.drawCircle(dest, 13, Paint()..color = Colors.white);
    canvas.drawCircle(dest, 9, Paint()..color = AppColors.tertiary);

    // posisi petugas
    final courier = _scale(part.last, size);
    canvas.drawCircle(courier, 14, Paint()..color = Colors.white);
    canvas.drawCircle(courier, 10, Paint()..color = AppColors.deep);
    canvas.drawCircle(courier, 4, Paint()..color = AppColors.mint);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.t != t;
}
