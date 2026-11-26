import 'package:flutter/material.dart';

import '../../domain/models/eco_info.dart';
import '../core/icon_map.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'info_view_model.dart';

/// Tab 4 (fitur buatan sendiri): Info Hijau berisi tips, promo, dan pengumuman.
class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key, required this.viewModel});

  final InfoViewModel viewModel;

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const ReCoinTopBar(),
            const PageTitle(
              pill: 'Info Hijau',
              title: 'Tips, Promo & Kabar',
              subtitle:
                  'Biar sampahmu dihargai lebih tinggi dan nggak ketinggalan kabar terbaru.',
            ),
            StateView(
              isLoading: vm.isLoading,
              error: vm.error,
              onRetry: vm.load,
              child: Column(children: [
                _filters(vm),
                const SizedBox(height: 12),
                if (vm.filteredInfos.isEmpty)
                  AppCard(
                    color: AppColors.surfaceLow,
                    child: Center(
                        child: Text('Belum ada info untuk kategori ini.',
                            style: ts(13, c: AppColors.slate))),
                  )
                else
                  for (final info in vm.filteredInfos) _infoCard(context, info),
              ]),
            ),
          ],
        );
      },
    );
  }

  Widget _filters(InfoViewModel vm) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: vm.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = vm.categories[i];
          final selected = c == vm.selectedCategory;
          return ChoiceChip(
            label: Text(c,
                style: ts(12,
                    w: FontWeight.w700,
                    c: selected ? Colors.white : AppColors.slate)),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surfaceLow,
            onSelected: (_) => vm.selectCategory(c),
          );
        },
      ),
    );
  }

  Pill _categoryPill(String category) {
    switch (category) {
      case 'Promo':
        return amberPill(category, icon: Icons.local_offer);
      case 'Pengumuman':
        return slatePill(category);
      default:
        return mintPill(category, icon: Icons.lightbulb_outline);
    }
  }

  Widget _infoCard(BuildContext context, EcoInfo info) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => showSheet(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(iconFor(info.icon), color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(info.title, style: ts(17, w: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _categoryPill(info.category),
            const SizedBox(width: 8),
            Text(info.date, style: ts(11, c: AppColors.slate)),
          ]),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(info.detail,
                style: ts(14, c: AppColors.slate, h: 1.6)),
          ),
          const SizedBox(height: 16),
          PrimaryButton('Tutup', onPressed: () => Navigator.pop(context)),
        ]),
      ),
      child: Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.mintTint, AppColors.mintSoft],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(iconFor(info.icon), size: 28, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _categoryPill(info.category),
              const SizedBox(width: 8),
              Text(info.date, style: ts(11, c: AppColors.slate)),
            ]),
            const SizedBox(height: 6),
            Text(info.title, style: ts(14, w: FontWeight.w700, h: 1.3)),
            const SizedBox(height: 2),
            Text(info.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ts(12, c: AppColors.slate, h: 1.4)),
          ]),
        ),
      ]),
    );
  }
}
