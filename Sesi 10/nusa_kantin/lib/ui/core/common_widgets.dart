import 'package:flutter/material.dart';

/// Kartu putih, sudut 16, outline tipis (sesuai DESIGN.md).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant.withAlpha(110),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Pill kategori ("Makanan Berat", "Kopi", ...).
class CategoryPill extends StatelessWidget {
  const CategoryPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// Bintang + angka rating.
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 16, color: cs.tertiary),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

/// Tombol "+" dengan badge jumlah yang sudah ada di keranjang.
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({
    super.key,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.onPressed,
  });

  final String itemId;
  final String itemName;
  final int quantity;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: quantity > 0,
      label: Text('$quantity'),
      child: IconButton.filled(
        key: Key('add_$itemId'),
        onPressed: onPressed,
        tooltip: 'Tambah $itemName',
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.add),
      ),
    );
  }
}

/// Stepper [-] 1 [+].
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          onPressed: onDecrement,
          tooltip: 'Kurangi',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 28),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton.filled(
          onPressed: onIncrement,
          tooltip: 'Tambah',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Chip pilihan (kategori, tipe pesanan, metode bayar).
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = selected ? cs.onPrimary : cs.onSurfaceVariant;
    return ChoiceChip(
      avatar: Icon(icon, size: 18, color: fg),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: cs.primary,
      backgroundColor: cs.surfaceContainerLowest,
      labelStyle: TextStyle(color: fg, fontWeight: FontWeight.w600),
      side: BorderSide(color: selected ? cs.primary : cs.outlineVariant),
      shape: const StadiumBorder(),
      onSelected: (_) => onSelected(),
    );
  }
}

/// Placeholder foto makanan (gradient + ikon per kategori).
/// Ganti isinya dengan Image.asset / Image.network kalau mau pakai foto asli.
/// Widget ini mengisi ruang dari parent-nya, jadi bungkus dengan SizedBox/AspectRatio.
class FoodThumb extends StatelessWidget {
  const FoodThumb({
    super.key,
    required this.kategori,
    this.borderRadius = 12,
    this.iconSize = 36,
  });

  final String kategori;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(kategori);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.colors,
        ),
      ),
      child: Center(
        child: Icon(style.icon, size: iconSize, color: const Color(0xB31F1B17)),
      ),
    );
  }
}

class _ThumbStyle {
  const _ThumbStyle(this.icon, this.colors);

  final IconData icon;
  final List<Color> colors;
}

_ThumbStyle _styleFor(String kategori) {
  switch (kategori) {
    case 'Makanan Berat':
      return const _ThumbStyle(
        Icons.lunch_dining,
        [Color(0xFFFFDDBA), Color(0xFFFFB865)],
      );
    case 'Cemilan':
      return const _ThumbStyle(
        Icons.bakery_dining,
        [Color(0xFFFFDBCC), Color(0xFFFFB693)],
      );
    case 'Minuman':
      return const _ThumbStyle(
        Icons.local_drink,
        [Color(0xFFD7F5D4), Color(0xFF88D982)],
      );
    case 'Kopi':
      return const _ThumbStyle(
        Icons.coffee,
        [Color(0xFFEBD9CC), Color(0xFFC9A58C)],
      );
    default:
      return const _ThumbStyle(
        Icons.fastfood,
        [Color(0xFFF1E6DF), Color(0xFFE1C0B2)],
      );
  }
}
