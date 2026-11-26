/// DATA UTAMA: jenis sampah anorganik yang punya kategori (Plastik, Kertas, Logam, Elektronik).
class WasteType {
  final String id;
  final String name;
  final String description;
  final String category;
  final int pricePerKg;
  final String icon;
  final String tag;

  const WasteType({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.pricePerKg,
    required this.icon,
    this.tag = '',
  });

  factory WasteType.fromJson(Map<String, dynamic> json) {
    return WasteType(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      pricePerKg: json['pricePerKg'] as int,
      icon: json['icon'] as String,
      tag: (json['tag'] as String?) ?? '',
    );
  }
}
