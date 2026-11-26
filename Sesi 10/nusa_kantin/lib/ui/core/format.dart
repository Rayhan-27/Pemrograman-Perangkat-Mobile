/// Format angka ke Rupiah, contoh: 19000 -> "Rp 19.000", -5000 -> "-Rp 5.000".
String rupiah(int value) {
  final negative = value < 0;
  final grouped = value.abs().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
      );
  return '${negative ? '-' : ''}Rp $grouped';
}
