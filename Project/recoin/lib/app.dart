import 'package:flutter/material.dart';

import 'config/dependencies.dart';
import 'ui/core/theme.dart';
import 'ui/shell/app_shell.dart';

class ReCoinApp extends StatelessWidget {
  const ReCoinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return withDependencies(
      child: MaterialApp(
        title: 'ReCoin',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AppShell(),
      ),
    );
  }
}
