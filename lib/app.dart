import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'services/app_controller.dart';
import 'theme/app_theme.dart';

/// Root Material 3 application widget for PackMate.
class PackMateApp extends StatefulWidget {
  const PackMateApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<PackMateApp> createState() => _PackMateAppState();
}

class _PackMateAppState extends State<PackMateApp> {
  @override
  void initState() {
    super.initState();
    widget.controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PackMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: AppShell(controller: widget.controller),
    );
  }
}
