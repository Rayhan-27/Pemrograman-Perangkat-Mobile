/// Satu menu yang dijual di kantin.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
    this.rating = 0,
  });

  final String id;
  final String nama;
  final String kategori;

  /// Harga dalam Rupiah (tanpa desimal).
  final int harga;
  final String deskripsi;

  /// Rating 0-5 (0 = belum ada rating). Dipakai untuk tampilan bintang di kartu.
  final double rating;

  @override
  bool operator ==(Object other) => other is MenuItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
