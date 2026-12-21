import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';
import 'services/attempt_store.dart';
import 'services/sqlite_attempt_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The screens only know AttemptStore; here we choose SQLite for the real app.
  attemptStore = SqliteAttemptStore();
  runApp(const FlipTapCodeApp());
}

class FlipTapCodeApp extends StatelessWidget {
  const FlipTapCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlipTapCode',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}
