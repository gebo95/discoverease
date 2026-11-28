import 'package:flutter/material.dart';

import 'features/main_shell/pages/main_shell_page.dart';
import 'services/app_telemetry.dart';
import 'shared/theme/de_theme.dart';

class DiscoverEaseApp extends StatelessWidget {
  const DiscoverEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DiscoverEase',
      theme: DETheme.lightTheme,
      navigatorObservers: AppTelemetry.observers,
      home: const MainShellPage(),
    );
  }
}
