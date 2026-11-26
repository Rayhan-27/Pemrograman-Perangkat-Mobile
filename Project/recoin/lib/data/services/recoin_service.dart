/// Service: sumber data contoh ReCoin.
/// Memakai Future.delayed() untuk mensimulasikan respons server.
class ReCoinService {
  ReCoinService({this.delay = const Duration(milliseconds: 700)});

  /// Lama simulasi jaringan. Di test dipakai Duration.zero.
  final Duration delay;

  Future<List<Map<String, dynamic>>> fetchWasteTypes() async {
    await Future.delayed(delay);
    return _wasteTypes;
  }

  Future<List<Map<String, dynamic>>> fetchPickupRequests() async {
    await Future.delayed(delay);
    return _pickupRequests;
  }

  Future<List<Map<String, dynamic>>> fetchInfos() async {
    await Future.delayed(delay);
    return _infos;
  }

  Future<List<Map<String, dynamic>>> fetchVouchers() async {
    await Future.delayed(delay);
    return _vouchers;
  }

  Future<List<Map<String, dynamic>>> fetchWithdrawDestinations() async {
    await Future.delayed(delay);
    return _destinations;
  }

  Future<List<Map<String, dynamic>>> fetchWithdrawals() async {
    await Future.delayed(delay);
    final now = DateTime.now();
    return [
      {
        'id': 'WD-89211',
        'destination': 'GoPay',
        'amount': 50000,
        'date': now.subtract(const Duration(days: 1, hours: 4)).toIso8601String(),
      },
    ];
  }

  // ===== Data utama: jenis sampah anorganik (4 kategori) =====
  static const List<Map<String, dynamic>> _wasteTypes = [
    {
      'id': 'w1',
      'name': 'Botol Plastik PET',
      'description': 'Botol air mineral bersih, botol bening',
      'category': 'Plastik',
      'pricePerKg': 3500,
      'icon': 'bottle',
      'tag': 'Populer',
    },
    {
      'id': 'w2',
      'name': 'Gelas Plastik & PP',
      'description': 'Gelas cup kopi/teh bersih tanpa sedotan',
      'category': 'Plastik',
      'pricePerKg': 2000,
      'icon': 'cup',
    },
    {
      'id': 'w3',
      'name': 'Jerigen & Plastik HDPE',
      'description': 'Jerigen, botol sampo, tutup botol keras',
      'category': 'Plastik',
      'pricePerKg': 2800,
      'icon': 'jug',
    },
    {
      'id': 'w4',
      'name': 'Kardus & Karton',
      'description': 'Kardus packing, box tebal dilipat rapi',
      'category': 'Kertas',
      'pricePerKg': 2200,
      'icon': 'box',
    },
    {
      'id': 'w5',
      'name': 'Kertas & Buku Bekas',
      'description': 'Kertas HVS putih, buku, dan majalah',
      'category': 'Kertas',
      'pricePerKg': 1800,
      'icon': 'paper',
    },
    {
      'id': 'w6',
      'name': 'Koran Bekas',
      'description': 'Koran dan brosur kering, tidak berminyak',
      'category': 'Kertas',
      'pricePerKg': 1500,
      'icon': 'newspaper',
    },
    {
      'id': 'w7',
      'name': 'Kaleng Aluminium',
      'description': 'Kaleng soda, minuman, dan seng tipis',
      'category': 'Logam',
      'pricePerKg': 9000,
      'icon': 'can',
      'tag': 'Nilai Tinggi',
    },
    {
      'id': 'w8',
      'name': 'Besi & Seng Bekas',
      'description': 'Paku, besi tipis, dan seng bersih',
      'category': 'Logam',
      'pricePerKg': 4000,
      'icon': 'metal',
    },
    {
      'id': 'w9',
      'name': 'Kabel & Charger Bekas',
      'description': 'Kabel usang, charger, dan adaptor bekas',
      'category': 'Elektronik',
      'pricePerKg': 12000,
      'icon': 'ewaste',
      'tag': 'Nilai Tinggi',
    },
    {
      'id': 'w10',
      'name': 'Baterai & Elektronik Kecil',
      'description': 'Baterai bekas dan elektronik kecil rusak',
      'category': 'Elektronik',
      'pricePerKg': 10000,
      'icon': 'battery',
    },
  ];

  // ===== Data aksi: permintaan penjemputan (3 selesai, 3 belum) =====
  // checkedCount = jumlah item checklist persiapan yang dicentang saat menjual.
  static const String _home =
      'Jl. Melati Indah No. 42, RT 03/RW 05, Kec. Sukasari, Kota Bandung';

  static const List<Map<String, dynamic>> _pickupRequests = [
    {
      'id': 'RC-88231',
      'wasteName': 'Botol Plastik PET',
      'category': 'Plastik',
      'weightKg': 3.0,
      'pricePerKg': 3500,
      'address': _home,
      'slot': 'Hari ini, 14:00 WIB',
      'officer': 'Dadan Hidayat',
      'isDone': false,
      'checkedCount': 3,
    },
    {
      'id': 'RC-88232',
      'wasteName': 'Kardus & Karton',
      'category': 'Kertas',
      'weightKg': 5.0,
      'pricePerKg': 2200,
      'address': _home,
      'slot': 'Hari ini, 14:00 WIB',
      'officer': 'Dadan Hidayat',
      'isDone': false,
      'checkedCount': 4,
    },
    {
      'id': 'RC-88240',
      'wasteName': 'Kabel & Charger Bekas',
      'category': 'Elektronik',
      'weightKg': 1.5,
      'pricePerKg': 12000,
      'address': 'Jl. Cemara Raya No. 12, Kec. Coblong, Kota Bandung',
      'slot': 'Besok, 10:00 WIB',
      'officer': 'Asep Sunandar',
      'isDone': false,
      'checkedCount': 2,
    },
    {
      'id': 'RC-87012',
      'wasteName': 'Botol Plastik PET',
      'category': 'Plastik',
      'weightKg': 4.5,
      'pricePerKg': 3500,
      'address': _home,
      'slot': 'Selesai',
      'officer': 'Bambang S.',
      'isDone': true,
    },
    {
      'id': 'RC-86544',
      'wasteName': 'Kardus & Karton',
      'category': 'Kertas',
      'weightKg': 8.0,
      'pricePerKg': 2200,
      'address': _home,
      'slot': 'Selesai',
      'officer': 'Asep Sunandar',
      'isDone': true,
    },
    {
      'id': 'RC-85120',
      'wasteName': 'Kaleng Aluminium',
      'category': 'Logam',
      'weightKg': 2.1,
      'pricePerKg': 9000,
      'address': _home,
      'slot': 'Selesai',
      'officer': 'Mas Joko',
      'isDone': true,
    },
  ];

  // ===== Data informasi: tips, promo, pengumuman =====
  static const List<Map<String, dynamic>> _infos = [
    {
      'id': 'i7',
      'title': 'Checklist Persiapan = Bonus Poin',
      'summary': 'Centang kondisi sampahmu saat menjual, tiap centang +10 poin.',
      'detail':
          'Saat menjadwalkan penjemputan, kamu akan melihat checklist persiapan sampah, misalnya sudah dibilas, sudah kering, dan sudah dipisah.\n\nSetiap item yang dicentang memberi bonus 10 poin hijau yang masuk setelah petugas selesai menimbang. Petugas akan memeriksa kondisi sampah saat penjemputan.',
      'category': 'Tips',
      'date': '26 Nov 2026',
      'icon': 'promo',
    },    {
      'id': 'i1',
      'title': 'Bilas & Keringkan Botol Plastik',
      'summary': 'Botol bersih dan kering dihargai lebih tinggi.',
      'detail':
          '1. Buang sisa isi botol.\n2. Bilas dengan air, kocok sebentar.\n3. Lepas tutup dan label jika mudah.\n4. Keringkan dengan posisi terbalik.\n\nBotol bersih dan kering dihargai lebih tinggi karena tidak perlu dicuci ulang oleh pihak daur ulang.',
      'category': 'Tips',
      'date': '24 Nov 2026',
      'icon': 'water',
    },
    {
      'id': 'i2',
      'title': 'Pipihkan Kardus & Ikat Rapi',
      'summary': 'Kardus rata lebih mudah diangkut petugas.',
      'detail':
          '1. Lepas lakban dan staples.\n2. Pipihkan kardus hingga rata.\n3. Tumpuk dan ikat dengan tali rafia.\n4. Simpan di tempat kering.\n\nKardus yang basah akan dikurangi bobotnya saat ditimbang.',
      'category': 'Tips',
      'date': '22 Nov 2026',
      'icon': 'box',
    },
    {
      'id': 'i3',
      'title': 'Poin Ganda Akhir Pekan',
      'summary': 'Setor sampah Sabtu-Minggu, poin hijau dikali dua.',
      'detail':
          'Selama bulan ini, setiap penjemputan yang diselesaikan pada hari Sabtu dan Minggu mendapat bonus poin hijau dua kali lipat.\n\nBerlaku untuk semua jenis sampah anorganik dan tanpa minimum berat.',
      'category': 'Promo',
      'date': '20 Nov 2026',
      'icon': 'promo',
    },
    {
      'id': 'i4',
      'title': 'Tukar Poin: Voucher Belanja',
      'summary': 'Voucher Alfamart, Indomaret, dan Gojek mulai 500 poin.',
      'detail':
          'Poin hijau kamu bisa ditukar dengan voucher belanja Alfamart Rp10.000 (500 poin), Indomaret Rp25.000 (1.200 poin), dan voucher GoRide Rp15.000 (700 poin).\n\nBuka tab Saldo, pilih Tukar Voucher, lalu tekan Tukar. Kode voucher langsung muncul dan tersimpan di Voucher Saya.',
      'category': 'Promo',
      'date': '18 Nov 2026',
      'icon': 'voucher',
    },
    {
      'id': 'i5',
      'title': 'Harga Kaleng Aluminium Naik',
      'summary': 'Sekarang Rp9.000 per kg, harga tertinggi bulan ini.',
      'detail':
          'Permintaan aluminium bekas meningkat, sehingga harga kaleng aluminium naik menjadi Rp9.000 per kg.\n\nPastikan kaleng kosong, dibilas, dan dipipihkan agar mudah diangkut.',
      'category': 'Pengumuman',
      'date': '17 Nov 2026',
      'icon': 'announce',
    },
    {
      'id': 'i6',
      'title': 'Jam Operasional Petugas',
      'summary': 'Penjemputan tersedia setiap hari pukul 08.00 - 17.00 WIB.',
      'detail':
          'Petugas ReCoin melayani penjemputan setiap hari pukul 08.00 sampai 17.00 WIB di area Kota Bandung.\n\nPermintaan yang masuk setelah pukul 17.00 akan dijadwalkan untuk hari berikutnya.',
      'category': 'Pengumuman',
      'date': '15 Nov 2026',
      'icon': 'clock',
    },
  ];

  // ===== Data wallet: voucher yang bisa ditukar dengan poin =====
  static const List<Map<String, dynamic>> _vouchers = [
    {
      'id': 'v1',
      'brand': 'Alfamart',
      'title': 'Voucher Belanja Rp10.000',
      'cost': 500,
      'icon': 'store',
      'color': 0xFFD32F2F,
    },
    {
      'id': 'v2',
      'brand': 'Indomaret',
      'title': 'Voucher Belanja Rp25.000',
      'cost': 1200,
      'icon': 'basket',
      'color': 0xFF1565C0,
    },
    {
      'id': 'v3',
      'brand': 'Tokopedia',
      'title': 'Diskon Rp20.000 min. belanja Rp100.000',
      'cost': 900,
      'icon': 'shopping',
      'color': 0xFF2E7D32,
    },
    {
      'id': 'v4',
      'brand': 'Gojek',
      'title': 'Voucher GoRide Rp15.000',
      'cost': 700,
      'icon': 'ride',
      'color': 0xFF00AA5B,
    },
    {
      'id': 'v5',
      'brand': 'PLN',
      'title': 'Token Listrik Rp20.000',
      'cost': 1000,
      'icon': 'electric',
      'color': 0xFFF9A825,
    },
    {
      'id': 'v6',
      'brand': 'Kopi Kenangan',
      'title': 'Gratis 1 Minuman Reguler',
      'cost': 650,
      'icon': 'coffee',
      'color': 0xFF6D4C41,
    },
  ];

  // ===== Data wallet: tujuan penarikan saldo =====
  static const List<Map<String, dynamic>> _destinations = [
    {
      'id': 'd1',
      'name': 'GoPay',
      'account': '0812-****-8890',
      'icon': 'gopay',
      'color': 0xFF00AA5B,
    },
    {
      'id': 'd2',
      'name': 'OVO',
      'account': '0812-9844-3211',
      'icon': 'ovo',
      'color': 0xFF6A1B9A,
    },
    {
      'id': 'd3',
      'name': 'DANA',
      'account': '0812-****-8890',
      'icon': 'dana',
      'color': 0xFF1565C0,
    },
    {
      'id': 'd4',
      'name': 'ShopeePay',
      'account': '0812-****-8890',
      'icon': 'shopeepay',
      'color': 0xFFEE4D2D,
    },
    {
      'id': 'd5',
      'name': 'LinkAja',
      'account': 'Hubungkan akun',
      'icon': 'linkaja',
      'color': 0xFFD32F2F,
      'requiresLink': true,
    },
    {
      'id': 'd6',
      'name': 'Transfer Bank',
      'account': 'BCA, Mandiri, BRI',
      'icon': 'bank',
      'color': 0xFF044B32,
    },
  ];
}
