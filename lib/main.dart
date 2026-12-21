import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/khata_models.dart';
import 'screens/home_shell.dart';
import 'screens/pin_lock_screen.dart';
import 'services/khata_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final store = KhataStore();
  await store.load();
  runApp(KhataApp(store: store));
}

/// Root widget wiring KhataScope, dynamic theme/accent, and PIN lock gate.
class KhataApp extends StatelessWidget {
  const KhataApp({super.key, required this.store});

  final KhataStore store;

  @override
  Widget build(BuildContext context) {
    return KhataScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final s = store.settings;
          final darkChoice = s.themeChoice == AppThemeChoice.amoled
              ? AppThemeChoice.amoled
              : AppThemeChoice.dark;
          final mode = s.followSystem
              ? ThemeMode.system
              : (s.themeChoice == AppThemeChoice.light
                  ? ThemeMode.light
                  : ThemeMode.dark);

          return MaterialApp(
            title: 'Khata Pro',
            debugShowCheckedModeBanner: false,
            themeMode: mode,
            theme: AppTheme.build(AppThemeChoice.light, s.accentKey),
            darkTheme: AppTheme.build(darkChoice, s.accentKey),
            home: store.isLocked ? const PinLockScreen() : const HomeShell(),
          );
        },
      ),
    );
  }
}
