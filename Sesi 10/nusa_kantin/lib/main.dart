import 'package:flutter/material.dart';

import 'ui/core/app_shell.dart';
import 'ui/core/app_theme.dart';
import 'ui/menu/menu_view_model.dart';

void main() => runApp(const NusaKantinApp());

class NusaKantinApp extends StatefulWidget {
  const NusaKantinApp({super.key, this.viewModel});

  /// Opsional: inject view model (berguna untuk test).
  final MenuViewModel? viewModel;

  @override
  State<NusaKantinApp> createState() => _NusaKantinAppState();
}

class _NusaKantinAppState extends State<NusaKantinApp> {
  late final MenuViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? MenuViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKantin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AppShell(viewModel: _viewModel),
    );
  }
}
