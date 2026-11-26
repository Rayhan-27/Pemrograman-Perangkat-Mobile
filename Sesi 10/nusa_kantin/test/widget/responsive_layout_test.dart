import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kantin/main.dart';
import 'package:nusa_kantin/ui/core/window_size.dart';
import 'package:nusa_kantin/ui/menu/menu_screen.dart';
import 'package:nusa_kantin/ui/menu/menu_view_model.dart';

/// Ukuran layar yang dipakai di test (dpr = 1.0, jadi physicalSize == logical size).
const Size phonePortrait = Size(400, 800);
const Size phoneLandscape = Size(800, 360);
const Size tablet = Size(1200, 800);

/// Set ukuran layar lewat tester.view.physicalSize lalu jalankan app.
Future<void> pumpApp(
  WidgetTester tester, {
  required Size size,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  await tester.pumpWidget(const NusaKantinApp());
  await tester.pumpAndSettle();
}

/// Tambah menu pertama (m01) ke keranjang lalu buka tab Pesanan.
Future<void> addFirstItemAndOpenPesanan(WidgetTester tester) async {
  final addButton = find.byKey(const Key('add_m01'));
  await tester.scrollUntilVisible(
    addButton,
    200,
    // Batasi ke dalam MenuScreen supaya tidak salah ambil Scrollable milik NavigationRail.
    scrollable: find
        .descendant(
          of: find.byType(MenuScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(addButton);
  // Tunggu SnackBar hilang supaya tidak menutupi navigasi.
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Pesanan Saya').first);
  await tester.pumpAndSettle();
}

void main() {
  group('WindowSize', () {
    test('batas breakpoint compact / medium / expanded', () {
      expect(WindowSize.fromWidth(0), WindowSize.compact);
      expect(WindowSize.fromWidth(599.9), WindowSize.compact);
      expect(WindowSize.fromWidth(600), WindowSize.medium);
      expect(WindowSize.fromWidth(839.9), WindowSize.medium);
      expect(WindowSize.fromWidth(840), WindowSize.expanded);
      expect(WindowSize.fromWidth(1600), WindowSize.expanded);
    });
  });

  group('MenuViewModel', () {
    test('total = subtotal - diskon mahasiswa', () {
      final vm = MenuViewModel();
      vm.add(vm.items[0]); // 19.000
      vm.add(vm.items[1]); // 17.000
      expect(vm.subtotal, 36000);
      expect(vm.discount, MenuViewModel.discountAmount);
      expect(vm.total, 31000);

      vm.clearCart();
      expect(vm.totalItems, 0);
      expect(vm.total, 0);
    });

    test('filter kategori dan pencarian', () {
      final vm = MenuViewModel();
      vm.setCategory('Kopi');
      expect(vm.items.every((i) => i.kategori == 'Kopi'), isTrue);

      vm.setCategory(null);
      vm.setQuery('geprek');
      expect(vm.items.length, 1);
    });
  });

  group('Layout responsif', () {
    testWidgets('HP portrait: NavigationBar + ListView, tanpa grid', (tester) async {
      await pumpApp(tester, size: phonePortrait);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(ListView), findsWidgets);
      expect(find.byType(SliverGrid), findsNothing);
      expect(find.byKey(const Key('detail_panel')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet: NavigationRail + grid + detail di samping', (tester) async {
      await pumpApp(tester, size: tablet);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(SliverGrid), findsOneWidget);
      expect(find.byKey(const Key('detail_panel')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HP landscape: tidak overflow, pakai NavigationRail', (tester) async {
      await pumpApp(tester, size: phoneLandscape);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(SliverGrid), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tab Pesanan: menu yang ditambah muncul beserta total', (tester) async {
      await pumpApp(tester, size: phonePortrait);
      await addFirstItemAndOpenPesanan(tester);

      expect(find.text('Pesanan Anda'), findsOneWidget);
      expect(find.byKey(const Key('order_line_m01')), findsOneWidget);
      // 1 x Nasi Ayam Geprek = Rp 19.000 (belum kena voucher min. Rp 20.000)
      expect(find.byKey(const Key('total_akhir')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('total_akhir'))).data,
        'Rp 19.000',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Teks 200% (tidak boleh overflow)', () {
    testWidgets('HP portrait: Menu + Pesanan', (tester) async {
      await pumpApp(tester, size: phonePortrait, textScale: 2.0);
      expect(tester.takeException(), isNull);

      await addFirstItemAndOpenPesanan(tester);
      expect(find.text('Pesanan Anda'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HP landscape: Menu + Pesanan', (tester) async {
      await pumpApp(tester, size: phoneLandscape, textScale: 2.0);
      expect(tester.takeException(), isNull);

      await addFirstItemAndOpenPesanan(tester);
      expect(find.text('Pesanan Anda'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet: Menu + Pesanan', (tester) async {
      await pumpApp(tester, size: tablet, textScale: 2.0);
      expect(tester.takeException(), isNull);

      await addFirstItemAndOpenPesanan(tester);
      expect(find.text('Pesanan Anda'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
