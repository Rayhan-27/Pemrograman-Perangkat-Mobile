/// DATA WALLET: voucher yang bisa ditukar dengan poin hijau.
class Voucher {
  final String id;
  final String brand;
  final String title;
  final int cost; // dalam poin
  final String icon;
  final int color; // warna brand (ARGB)

  const Voucher({
    required this.id,
    required this.brand,
    required this.title,
    required this.cost,
    required this.icon,
    required this.color,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      id: json['id'] as String,
      brand: json['brand'] as String,
      title: json['title'] as String,
      cost: json['cost'] as int,
      icon: json['icon'] as String,
      color: json['color'] as int,
    );
  }
}

/// Voucher yang sudah ditukar pengguna beserta kodenya.
class RedeemedVoucher {
  final Voucher voucher;
  final String code;
  final DateTime redeemedAt;

  const RedeemedVoucher({
    required this.voucher,
    required this.code,
    required this.redeemedAt,
  });
}
