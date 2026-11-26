import 'prep_checklist.dart';

/// DATA AKSI: permintaan penjemputan sampah.
/// Saat petugas selesai menimbang, saldo dan poin pengguna bertambah.
/// Item checklist persiapan yang dicentang saat menjual memberi bonus poin.
class PickupRequest {
  final String id;
  final String wasteName;
  final String category;
  final double weightKg;
  final int pricePerKg;
  final String address;
  final String slot;
  final String officer;
  final bool isDone;

  /// Jumlah item checklist persiapan yang dicentang saat menjual.
  final int checkedCount;

  const PickupRequest({
    required this.id,
    required this.wasteName,
    required this.category,
    required this.weightKg,
    required this.pricePerKg,
    required this.address,
    required this.slot,
    required this.officer,
    required this.isDone,
    this.checkedCount = 0,
  });

  factory PickupRequest.fromJson(Map<String, dynamic> json) {
    return PickupRequest(
      id: json['id'] as String,
      wasteName: json['wasteName'] as String,
      category: json['category'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      pricePerKg: json['pricePerKg'] as int,
      address: json['address'] as String,
      slot: json['slot'] as String,
      officer: json['officer'] as String,
      isDone: json['isDone'] as bool,
      checkedCount: (json['checkedCount'] as int?) ?? 0,
    );
  }

  PickupRequest copyWith({
    String? id,
    String? wasteName,
    String? category,
    double? weightKg,
    int? pricePerKg,
    String? address,
    String? slot,
    String? officer,
    bool? isDone,
    int? checkedCount,
  }) {
    return PickupRequest(
      id: id ?? this.id,
      wasteName: wasteName ?? this.wasteName,
      category: category ?? this.category,
      weightKg: weightKg ?? this.weightKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      address: address ?? this.address,
      slot: slot ?? this.slot,
      officer: officer ?? this.officer,
      isDone: isDone ?? this.isDone,
      checkedCount: checkedCount ?? this.checkedCount,
    );
  }

  /// Uang yang masuk ke saldo.
  int get total => (pricePerKg * weightKg).round();

  /// Poin dasar: 1 poin per Rp100.
  int get basePoints => total ~/ 100;

  /// Bonus poin dari checklist persiapan yang dicentang.
  int get bonusPoints => checkedCount * prepBonusPerItem;

  /// Total poin hijau yang didapat saat penjemputan selesai.
  int get points => basePoints + bonusPoints;

  /// Perkiraan CO2 yang dicegah (kg).
  double get co2 => weightKg * 0.4;
}
