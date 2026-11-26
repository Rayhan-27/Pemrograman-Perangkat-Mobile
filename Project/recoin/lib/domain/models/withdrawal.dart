/// DATA WALLET: tujuan penarikan saldo (e-wallet atau bank).
class WithdrawDestination {
  final String id;
  final String name;
  final String account;
  final String icon;
  final int color; // warna brand (ARGB)

  /// Akun harus dihubungkan dulu sebelum dipakai (misalnya LinkAja).
  final bool requiresLink;

  const WithdrawDestination({
    required this.id,
    required this.name,
    required this.account,
    required this.icon,
    required this.color,
    this.requiresLink = false,
  });

  factory WithdrawDestination.fromJson(Map<String, dynamic> json) {
    return WithdrawDestination(
      id: json['id'] as String,
      name: json['name'] as String,
      account: json['account'] as String,
      icon: json['icon'] as String,
      color: json['color'] as int,
      requiresLink: (json['requiresLink'] as bool?) ?? false,
    );
  }
}

/// Riwayat penarikan saldo.
class Withdrawal {
  final String id;
  final String destination;
  final int amount;
  final DateTime date;

  const Withdrawal({
    required this.id,
    required this.destination,
    required this.amount,
    required this.date,
  });

  factory Withdrawal.fromJson(Map<String, dynamic> json) {
    return Withdrawal(
      id: json['id'] as String,
      destination: json['destination'] as String,
      amount: json['amount'] as int,
      date: DateTime.parse(json['date'] as String),
    );
  }
}
