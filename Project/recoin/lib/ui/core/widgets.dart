import 'package:flutter/material.dart';

import 'app_user.dart';
import 'theme.dart';

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

BoxDecoration cardDeco({Color color = Colors.white, double radius = 16}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.primary.withOpacity(.08)),
    boxShadow: [
      BoxShadow(
          color: AppColors.primary.withOpacity(.06),
          blurRadius: 16,
          spreadRadius: -2,
          offset: const Offset(0, 4)),
      BoxShadow(
          color: Colors.black.withOpacity(.04),
          blurRadius: 3,
          offset: const Offset(0, 1)),
    ],
  );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets margin;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = Colors.white,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      margin: margin,
      padding: padding,
      decoration: cardDeco(color: color),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  final IconData? icon;
  const Pill(this.text,
      {super.key, required this.bg, required this.fg, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
        ],
        Text(text, style: ts(11, w: FontWeight.w600, c: fg)),
      ]),
    );
  }
}

Pill mintPill(String t, {IconData? icon}) =>
    Pill(t, bg: AppColors.mintTint, fg: AppColors.primary, icon: icon);
Pill amberPill(String t, {IconData? icon}) =>
    Pill(t, bg: AppColors.amberTint, fg: AppColors.amberText, icon: icon);
Pill slatePill(String t) =>
    Pill(t, bg: AppColors.surfaceLow, fg: AppColors.slate);

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  const PrimaryButton(this.label, {super.key, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.surfaceLow,
          disabledForegroundColor: AppColors.slate.withOpacity(.6),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: ts(14,
                    w: FontWeight.w700,
                    c: onPressed == null
                        ? AppColors.slate.withOpacity(.6)
                        : Colors.white)),
          ),
        ]),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(children: [
        Expanded(child: Text(title, style: ts(18, w: FontWeight.w700))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Top bar memakai logo horizontal ReCoin.
class ReCoinTopBar extends StatelessWidget {
  const ReCoinTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(children: [
        Image.asset('assets/images/logo_horizontal.png',
            height: 34, semanticLabel: 'Logo ReCoin'),
        const Spacer(),
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.deep,
          child: Text(AppUser.initial,
              style: ts(15, w: FontWeight.w800, c: Colors.white)),
        ),
      ]),
    );
  }
}

/// Judul halaman (dipakai tab 2-4).
class PageTitle extends StatelessWidget {
  final String pill;
  final String title;
  final String subtitle;
  const PageTitle(
      {super.key,
      required this.pill,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        mintPill(pill, icon: Icons.eco_outlined),
        const SizedBox(height: 10),
        Text(title, style: ts(26, w: FontWeight.w800, c: AppColors.deep)),
        const SizedBox(height: 4),
        Text(subtitle, style: ts(13, c: AppColors.slate, h: 1.4)),
      ]),
    );
  }
}

/// Menampilkan loading / error (dengan tombol coba lagi) / isi.
class StateView extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final Widget child;
  const StateView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 40, color: AppColors.slate),
          const SizedBox(height: 12),
          Text(error!,
              textAlign: TextAlign.center,
              style: ts(13, c: AppColors.slate, h: 1.4)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ]),
      );
    }
    return child;
  }
}

void showSheet(BuildContext context, Widget child) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, 20 + MediaQuery.of(sheetContext).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.slate.withOpacity(.3),
                  borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 16),
          child,
        ]),
      ),
    ),
  );
}
