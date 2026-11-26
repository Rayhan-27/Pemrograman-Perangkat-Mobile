import 'package:flutter/foundation.dart';

import '../../data/repositories/menu_repository.dart';
import '../../domain/models/menu_item.dart';

enum OrderType { dineIn, takeAway }

enum PaymentMethod { qris, saldo }

/// Satu baris di keranjang (menu + jumlah).
class CartLine {
  const CartLine({required this.item, required this.quantity});

  final MenuItem item;
  final int quantity;

  int get total => item.harga * quantity;
}

/// State untuk halaman Menu & Pesanan (dipakai bersama supaya keranjang sinkron).
class MenuViewModel extends ChangeNotifier {
  MenuViewModel({MenuRepository repository = const MenuRepository()})
      : _items = repository.getMenuItems(),
        categories = repository.getKategori() {
    if (_items.isNotEmpty) _selected = _items.first;
  }

  /// Voucher mahasiswa: potongan [discountAmount] untuk belanja minimal
  /// [minSubtotalForDiscount].
  static const int minSubtotalForDiscount = 20000;
  static const int discountAmount = 5000;

  /// Saldo kantin (dummy).
  static const int saldoKantin = 84500;

  final List<MenuItem> _items;
  final List<String> categories;
  final Map<String, int> _cart = <String, int>{};

  String _query = '';
  String? _category; // null = Semua
  MenuItem? _selected;
  OrderType _orderType = OrderType.dineIn;
  PaymentMethod _paymentMethod = PaymentMethod.qris;

  // ---------------- Menu ----------------

  String get query => _query;
  String? get selectedCategory => _category;
  MenuItem? get selectedItem => _selected;

  /// Daftar menu setelah difilter kategori + pencarian.
  List<MenuItem> get items {
    final q = _query.trim().toLowerCase();
    return _items.where((item) {
      final okCategory = _category == null || item.kategori == _category;
      final okQuery = q.isEmpty ||
          item.nama.toLowerCase().contains(q) ||
          item.deskripsi.toLowerCase().contains(q);
      return okCategory && okQuery;
    }).toList(growable: false);
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(String? category) {
    _category = category;
    notifyListeners();
  }

  void select(MenuItem item) {
    _selected = item;
    notifyListeners();
  }

  // ---------------- Keranjang ----------------

  int quantityOf(MenuItem item) => _cart[item.id] ?? 0;

  List<CartLine> get cartLines => [
        for (final entry in _cart.entries)
          CartLine(
            item: _items.firstWhere((item) => item.id == entry.key),
            quantity: entry.value,
          ),
      ];

  int get totalItems => _cart.values.fold(0, (sum, qty) => sum + qty);

  int get subtotal =>
      cartLines.fold(0, (sum, line) => sum + line.total);

  int get discount =>
      subtotal >= minSubtotalForDiscount ? discountAmount : 0;

  int get total => subtotal - discount;

  /// Kekurangan belanja supaya voucher aktif (0 kalau sudah aktif).
  int get remainingForDiscount {
    final remaining = minSubtotalForDiscount - subtotal;
    return remaining > 0 ? remaining : 0;
  }

  void add(MenuItem item) {
    _cart[item.id] = quantityOf(item) + 1;
    notifyListeners();
  }

  void remove(MenuItem item) {
    final current = quantityOf(item);
    if (current <= 1) {
      _cart.remove(item.id);
    } else {
      _cart[item.id] = current - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // ---------------- Pesanan ----------------

  OrderType get orderType => _orderType;
  PaymentMethod get paymentMethod => _paymentMethod;

  void setOrderType(OrderType type) {
    _orderType = type;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    notifyListeners();
  }

  bool get canPay =>
      _cart.isNotEmpty &&
      (_paymentMethod == PaymentMethod.qris || saldoKantin >= total);
}
