/// Bonus poin hijau untuk setiap item checklist persiapan yang dicentang
/// saat menjual sampah. Bonus cair setelah penjemputan selesai.
const int prepBonusPerItem = 10;

/// Pertanyaan checklist persiapan sampah, disesuaikan dengan kategorinya.
List<String> prepChecklistFor(String category) {
  switch (category) {
    case 'Plastik':
      return const [
        'Sudah dibilas, tidak ada sisa isi atau makanan',
        'Tutup, label, dan sedotan sudah dilepas',
        'Sudah dikeringkan',
        'Sudah dipisah dari jenis sampah lain',
      ];
    case 'Kertas':
      return const [
        'Kering, tidak basah atau berminyak',
        'Lakban, staples, dan klip sudah dilepas',
        'Sudah dipipihkan atau ditumpuk dan diikat rapi',
        'Sudah dipisah dari jenis sampah lain',
      ];
    case 'Logam':
      return const [
        'Sudah dibilas, tidak ada sisa isi',
        'Kaleng sudah dipipihkan',
        'Sudah dikeringkan',
        'Sudah dipisah dari jenis sampah lain',
      ];
    case 'Elektronik':
      return const [
        'Baterai sudah dikeluarkan dari perangkat',
        'Bersih dari debu dan kotoran',
        'Kabel digulung atau dikumpulkan dalam satu wadah',
        'Sudah dipisah dari jenis sampah lain',
      ];
    default:
      return const [
        'Sudah dibersihkan dari sisa isi atau kotoran',
        'Sudah dikeringkan',
        'Sudah dipisah dari jenis sampah lain',
      ];
  }
}
