import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'services/local_storage_service.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';
import 'theme/app_theme.dart';

class OfficeExitApp extends StatefulWidget {
  const OfficeExitApp({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<OfficeExitApp> createState() => _OfficeExitAppState();
}

class _OfficeExitAppState extends State<OfficeExitApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      storage: widget.storage ?? InMemoryLocalStorageService(),
    );
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Office Exit',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _controller.themeMode,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
