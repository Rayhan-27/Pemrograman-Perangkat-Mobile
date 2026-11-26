/// DATA INFORMASI: kabar, tips pemilahan, promo, dan pengumuman ReCoin.
class EcoInfo {
  final String id;
  final String title;
  final String summary;
  final String detail;
  final String category;
  final String date;
  final String icon;

  const EcoInfo({
    required this.id,
    required this.title,
    required this.summary,
    required this.detail,
    required this.category,
    required this.date,
    required this.icon,
  });

  factory EcoInfo.fromJson(Map<String, dynamic> json) {
    return EcoInfo(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      detail: json['detail'] as String,
      category: json['category'] as String,
      date: json['date'] as String,
      icon: json['icon'] as String,
    );
  }
}
