import 'package:flutter/material.dart';

/// Model hanya menyimpan nama ikon (String); View yang mengubahnya jadi IconData.
IconData iconFor(String key) {
  switch (key) {
    case 'bottle':
      return Icons.local_drink;
    case 'cup':
      return Icons.local_cafe;
    case 'jug':
      return Icons.water_drop;
    case 'box':
      return Icons.inventory_2;
    case 'paper':
      return Icons.menu_book;
    case 'newspaper':
      return Icons.newspaper;
    case 'can':
      return Icons.sports_bar;
    case 'metal':
      return Icons.hardware;
    case 'ewaste':
      return Icons.power;
    case 'battery':
      return Icons.battery_charging_full;
    case 'water':
      return Icons.water_drop;
    case 'promo':
      return Icons.local_offer;
    case 'voucher':
      return Icons.confirmation_number;
    case 'announce':
      return Icons.campaign;
    case 'clock':
      return Icons.schedule;
    // voucher
    case 'store':
      return Icons.storefront;
    case 'basket':
      return Icons.shopping_basket;
    case 'shopping':
      return Icons.shopping_bag;
    case 'ride':
      return Icons.two_wheeler;
    case 'electric':
      return Icons.bolt;
    case 'coffee':
      return Icons.coffee;
    // tujuan penarikan saldo
    case 'gopay':
      return Icons.account_balance_wallet;
    case 'ovo':
      return Icons.wallet;
    case 'dana':
      return Icons.credit_card;
    case 'shopeepay':
      return Icons.shopping_bag_outlined;
    case 'linkaja':
      return Icons.link;
    case 'bank':
      return Icons.account_balance_outlined;
    default:
      return Icons.recycling;
  }
}
