import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';
import 'services/attempt_store.dart';
import 'services/haptic_service.dart';
import 'services/settings_store.dart';
import 'services/sqlite_attempt_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The app is made for portrait phones only.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // The screens only know the abstract AttemptStore and SettingsStore
  // (Dependency Inversion); here we choose SQLite for the real app.
  // One object, one database, used for both jobs.
  final sqlite = SqliteAttemptStore();
  attemptStore = sqlite;
  settingsStore = sqlite;

  // Load the saved vibration setting. On any error we keep vibration on.
  try {
    HapticService.enabled =
        (await settingsStore.getSetting('vibration')) != '0';
  } catch (_) {
    HapticService.enabled = true;
  }
  runApp(const FlipTapCodeApp());
}

class FlipTapCodeApp extends StatelessWidget {
  const FlipTapCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flip Tap Code',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}
