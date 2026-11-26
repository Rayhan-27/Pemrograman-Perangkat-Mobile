import '../../domain/models/menu_item.dart';

/// Sumber data menu kantin (in-memory / dummy).
class MenuRepository {
  const MenuRepository();

  static const List<String> _kategori = [
    'Makanan Berat',
    'Cemilan',
    'Minuman',
    'Kopi',
  ];

  static const List<MenuItem> _items = [
    MenuItem(
      id: 'm01',
      nama: 'Nasi Ayam Geprek Sambal Korek',
      kategori: 'Makanan Berat',
      harga: 19000,
      rating: 4.9,
      deskripsi:
          'Ayam krispi gurih digeprek sambal korek pedas segar rawit domba, lengkap lalapan kol goreng.',
    ),
    MenuItem(
      id: 'm02',
      nama: 'Mie Goreng Kantin Spesial',
      kategori: 'Makanan Berat',
      harga: 17000,
      rating: 4.8,
      deskripsi:
          'Mie kuning kenyal racikan bumbu khas Jawa, topping telur mata sapi, suwir ayam, dan acar segar.',
    ),
    MenuItem(
      id: 'm03',
      nama: 'Nasi Rendang Kampus',
      kategori: 'Makanan Berat',
      harga: 24000,
      rating: 4.9,
      deskripsi:
          'Daging sapi empuk bumbu rempah kelapa sangrai Minang otentik, disiram kuah gulai dan daun singkong.',
    ),
    MenuItem(
      id: 'm04',
      nama: 'Soto Ayam Lamongan',
      kategori: 'Makanan Berat',
      harga: 16000,
      rating: 4.7,
      deskripsi:
          'Kuah kuning hangat dengan suwiran ayam, telur rebus, soun, dan taburan koya gurih.',
    ),
    MenuItem(
      id: 'm05',
      nama: 'Tahu Bakso Krispi (Isi 4)',
      kategori: 'Cemilan',
      harga: 12000,
      rating: 4.7,
      deskripsi:
          'Tahu goreng renyah isi adonan daging sapi cincang kenyal, disajikan dengan cabe rawit ijo & saus sambal kecap.',
    ),
    MenuItem(
      id: 'm06',
      nama: 'Tahu Walik Krispi (Isi 5)',
      kategori: 'Cemilan',
      harga: 10000,
      rating: 4.6,
      deskripsi: 'Tahu terbalik gurih dengan isian ayam daun bawang kenyal renyah.',
    ),
    MenuItem(
      id: 'm07',
      nama: 'Pisang Goreng Keju',
      kategori: 'Cemilan',
      harga: 11000,
      rating: 4.5,
      deskripsi: 'Pisang kepok goreng crispy, ditaburi parutan keju dan susu kental manis.',
    ),
    MenuItem(
      id: 'm08',
      nama: 'Es Teh Manis Jumbo',
      kategori: 'Minuman',
      harga: 5000,
      rating: 4.9,
      deskripsi:
          'Seduhan teh melati Solo wangi pekat dengan es batu melimpah & gula tebu asli pelepas dahaga siang panas.',
    ),
    MenuItem(
      id: 'm09',
      nama: 'Es Teh Lemon Jumbo',
      kategori: 'Minuman',
      harga: 6000,
      rating: 4.6,
      deskripsi: 'Seduhan teh melati wangi dengan perasan lemon segar dingin.',
    ),
    MenuItem(
      id: 'm10',
      nama: 'Es Kopi Susu Gula Aren',
      kategori: 'Kopi',
      harga: 14000,
      rating: 4.8,
      deskripsi:
          'Espresso robusta Lampung dipadu susu creamy dan gula aren kelapa organik, teman nugas sampai sore.',
    ),
    MenuItem(
      id: 'm11',
      nama: 'Kopi Hitam Tubruk',
      kategori: 'Kopi',
      harga: 8000,
      rating: 4.5,
      deskripsi: 'Kopi tubruk tradisional diseduh panas, pahit mantap untuk begadang tugas.',
    ),
  ];

  List<MenuItem> getMenuItems() => _items;

  List<String> getKategori() => _kategori;
}
