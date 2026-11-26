import 'package:flutter/widgets.dart';

/// Kelas ukuran jendela (mengikuti window size class Material 3):
/// compact (< 600), medium (600-839), expanded (>= 840).
enum WindowSize {
  compact,
  medium,
  expanded;

  static const double compactMax = 600;
  static const double mediumMax = 840;

  static WindowSize fromWidth(double width) {
    if (width < compactMax) return WindowSize.compact;
    if (width < mediumMax) return WindowSize.medium;
    return WindowSize.expanded;
  }

  /// Ambil kelas ukuran dari lebar layar saat ini.
  static WindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  bool get isCompact => this == WindowSize.compact;
}
