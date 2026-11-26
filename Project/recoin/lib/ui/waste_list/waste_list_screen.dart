import 'package:flutter/material.dart';

import '../../domain/models/waste_type.dart';
import '../core/format.dart';
import '../core/icon_map.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'sell_sheet.dart';
import 'waste_list_view_model.dart';

/// Tab 2: daftar jenis sampah per kategori memakai SegmentedButton.
class WasteListScreen extends StatefulWidget {
  const WasteListScreen({super.key, required this.viewModel});

  final WasteListViewModel viewModel;

  @override
  State<WasteListScreen> createState() => _WasteListScreenState();
}

class _WasteListScreenState extends State<WasteListScreen> {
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
              pill: 'Kategori Sampah Anorganik',
              title: 'Pilih Jenis Sampah',
              subtitle:
                  'Pilah sampah bersih & kering untuk nilai tukar koin terbaik.',
            ),
            StateView(
              isLoading: vm.isLoading,
              error: vm.error,
              onRetry: vm.load,
              child: Column(children: [
                _segments(vm),
                const SizedBox(height: 16),
                for (final w in vm.items) _wasteCard(context, w),
              ]),
            ),
          ],
        );
      },
    );
  }

  Widget _segments(WasteListViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            selectedBackgroundColor: AppColors.primary,
            selectedForegroundColor: Colors.white,
          ),
          segments: [
            for (final c in vm.categories)
              ButtonSegment<String>(
                value: c,
                label: Text(c, style: ts(12, w: FontWeight.w700)),
              ),
          ],
          selected: {vm.selectedCategory},
          onSelectionChanged: (s) => vm.selectCategory(s.first),
        ),
      ),
    );
  }

  Widget _wasteCard(BuildContext context, WasteType w) {
    final highValue = w.tag == 'Nilai Tinggi';
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              color: highValue ? AppColors.amberTint : AppColors.mintTint,
              borderRadius: BorderRadius.circular(12)),
          child: Icon(iconFor(w.icon),
              color: highValue ? AppColors.amberText : AppColors.primary,
              size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(w.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(15, w: FontWeight.w700)),
              ),
              if (w.tag.isNotEmpty) ...[
                const SizedBox(width: 6),
                highValue ? amberPill(w.tag) : slatePill(w.tag),
              ],
            ]),
            Text(w.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ts(12, c: AppColors.slate)),
            const SizedBox(height: 2),
            Text('${fmtRp(w.pricePerKg)} / kg',
                style: ts(13, w: FontWeight.w700, c: AppColors.primary)),
          ]),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => showSellSheet(context, w),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.deep,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text('Jual',
              style: ts(13, w: FontWeight.w700, c: Colors.white)),
        ),
      ]),
    );
  }
}
