import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/pickup_request_repository.dart';
import '../../domain/models/prep_checklist.dart';
import '../../domain/models/waste_type.dart';
import '../core/format.dart';
import '../core/icon_map.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

const List<String> _addressLabels = ['Rumah Utama', 'Kantor'];
const List<String> _addresses = [
  'Jl. Melati Indah No. 42, RT 03/RW 05, Kec. Sukasari, Kota Bandung',
  'Jl. Cemara Raya No. 12, Kec. Coblong, Kota Bandung',
];
const List<String> _slots = [
  'Besok, 10:00 - 12:00 WIB',
  'Besok, 13:00 - 15:00 WIB',
  'Lusa, 10:00 - 12:00 WIB',
  'Lusa, 13:00 - 15:00 WIB',
];

/// Form request penjemputan untuk satu jenis sampah.
/// Berisi checklist persiapan sampah; tiap item yang dicentang memberi bonus
/// poin setelah penjemputan selesai.
Future<void> showSellSheet(BuildContext context, WasteType type) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => SellSheet(wasteType: type),
  );
}

class SellSheet extends StatefulWidget {
  const SellSheet({super.key, required this.wasteType});

  final WasteType wasteType;

  @override
  State<SellSheet> createState() => _SellSheetState();
}

class _SellSheetState extends State<SellSheet> {
  double _kg = 1.0;
  int _addressIndex = 0;
  int _slotIndex = 0;
  bool _submitting = false;

  late final List<String> _questions =
      prepChecklistFor(widget.wasteType.category);
  late final List<bool> _checked = List<bool>.filled(_questions.length, false);

  int get _estimate => (widget.wasteType.pricePerKg * _kg).round();
  int get _checkedCount => _checked.where((c) => c).length;
  int get _checkBonus => _checkedCount * prepBonusPerItem;
  int get _bonus => _estimate ~/ 100 + _checkBonus;

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = context.read<PickupRequestRepository>();
    setState(() => _submitting = true);
    try {
      final request = await repository.create(
        wasteType: widget.wasteType,
        weightKg: _kg,
        address: _addresses[_addressIndex],
        slot: _slots[_slotIndex],
        checkedCount: _checkedCount,
      );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
              'Penjemputan ${request.id} dijadwalkan! Pantau di Beranda.'),
        ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      toast(context, 'Gagal membuat permintaan. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wasteType;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.slate.withOpacity(.3),
                  borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 16),
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(iconFor(w.icon), color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Request Penjemputan',
                        style: ts(12, c: AppColors.slate)),
                    Text(w.name, style: ts(17, w: FontWeight.w700)),
                    Text('${fmtRp(w.pricePerKg)} / kg',
                        style: ts(12,
                            w: FontWeight.w700, c: AppColors.primary)),
                  ]),
            ),
          ]),
          const SizedBox(height: 16),
          _weightStepper(),
          const SizedBox(height: 16),
          _choiceSection(
            title: 'Alamat Penjemputan',
            count: _addresses.length,
            selected: _addressIndex,
            titleOf: (i) => _addressLabels[i],
            subtitleOf: (i) => _addresses[i],
            onSelect: (i) => setState(() => _addressIndex = i),
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 12),
          _choiceSection(
            title: 'Waktu Penjemputan',
            count: _slots.length,
            selected: _slotIndex,
            titleOf: (i) => _slots[i],
            subtitleOf: null,
            onSelect: (i) => setState(() => _slotIndex = i),
            icon: Icons.calendar_month_outlined,
          ),
          const SizedBox(height: 16),
          _prepChecklist(),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.mintTint,
                borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estimasi diterima',
                          style: ts(11, c: AppColors.slate)),
                      Text(fmtRp(_estimate),
                          style: ts(20,
                              w: FontWeight.w800, c: AppColors.deep)),
                      if (_checkBonus > 0)
                        Text('Termasuk bonus checklist +$_checkBonus Poin',
                            style: ts(11, c: AppColors.amberText)),
                    ]),
              ),
              Pill('+$_bonus Poin',
                  bg: AppColors.amberTint,
                  fg: AppColors.amberText,
                  icon: Icons.stars),
            ]),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            _submitting ? 'Memproses...' : 'Jadwalkan Penjemputan',
            icon: Icons.local_shipping_outlined,
            onPressed: _submitting ? null : _submit,
          ),
        ]),
      ),
    );
  }

  /// Checklist kondisi sampah. Dicentang = bonus poin di akhir penjualan.
  Widget _prepChecklist() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
          color: AppColors.surfaceLow, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('Checklist Persiapan Sampah',
                style: ts(13, w: FontWeight.w700)),
          ),
          Pill('$_checkedCount/${_questions.length} • +$_checkBonus Poin',
              bg: AppColors.amberTint,
              fg: AppColors.amberText,
              icon: Icons.stars),
        ]),
        const SizedBox(height: 4),
        Text(
            'Centang yang sudah kamu lakukan. Tiap centang +$prepBonusPerItem Poin setelah penjemputan selesai.',
            style: ts(11, c: AppColors.slate, h: 1.4)),
        const SizedBox(height: 4),
        for (int i = 0; i < _questions.length; i++)
          CheckboxListTile(
            value: _checked[i],
            onChanged: (v) => setState(() => _checked[i] = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            dense: true,
            contentPadding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            title: Text(_questions[i], style: ts(13, w: FontWeight.w600)),
          ),
        Text('Petugas akan memeriksa kondisi sampah saat penimbangan.',
            style: ts(11, c: AppColors.slate)),
        const SizedBox(height: 4),
      ]),
    );
  }

  Widget _weightStepper() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: AppColors.surfaceLow, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Text('Perkiraan Berat:', style: ts(12, c: AppColors.slate)),
        const Spacer(),
        _stepBtn(Icons.remove, _kg > 0.5 ? () => setState(() => _kg -= 0.5) : null,
            false),
        SizedBox(
          width: 80,
          child: Text('${fmtKg(_kg)} Kg',
              textAlign: TextAlign.center,
              style: ts(16, w: FontWeight.w700)),
        ),
        _stepBtn(Icons.add, _kg < 99 ? () => setState(() => _kg += 0.5) : null,
            true),
      ]),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback? onTap, bool filled) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: filled ? AppColors.deep : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border:
              filled ? null : Border.all(color: AppColors.primary.withOpacity(.12)),
        ),
        child: Icon(icon,
            size: 20,
            color: filled
                ? Colors.white
                : (onTap == null
                    ? AppColors.slate.withOpacity(.4)
                    : AppColors.primary)),
      ),
    );
  }

  Widget _choiceSection({
    required String title,
    required int count,
    required int selected,
    required String Function(int) titleOf,
    required String Function(int)? subtitleOf,
    required ValueChanged<int> onSelect,
    required IconData icon,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: ts(12, c: AppColors.slate)),
      const SizedBox(height: 6),
      for (int i = 0; i < count; i++)
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: i == selected
                ? AppColors.mintTint.withOpacity(.6)
                : AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: i == selected ? AppColors.primary : Colors.transparent),
          ),
          child: ListTile(
            dense: true,
            leading: Icon(icon, color: AppColors.deep),
            title: Text(titleOf(i), style: ts(13, w: FontWeight.w700)),
            subtitle: subtitleOf == null
                ? null
                : Text(subtitleOf(i),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ts(11, c: AppColors.slate)),
            trailing: Icon(
                i == selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: AppColors.primary),
            onTap: () => onSelect(i),
          ),
        ),
    ]);
  }
}
