import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';
import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'pages/register_page.dart';
import 'pages/splash_page.dart';
import 'providers/favorites_provider.dart';
import 'providers/motorcycle_provider.dart';
import 'providers/theme_provider.dart';
import 'services/database_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/preferences_service.dart';
import 'services/wikipedia_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin (Firebase, SharedPreferences) sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Baca tema tersimpan dulu agar aplikasi tidak "berkedip" ganti tema.
  final themeProvider = ThemeProvider(PreferencesService());
  await themeProvider.load();

  runApp(KlasikMotorApp(themeProvider: themeProvider));
}

class KlasikMotorApp extends StatelessWidget {
  const KlasikMotorApp({super.key, required this.themeProvider});

  final ThemeProvider themeProvider;
//git add
  @override
  Widget build(BuildContext context) {
    // MultiProvider di root: semua halaman bisa mengakses provider di bawah.
    return MultiProvider(
      providers: [
        Provider<FirebaseAuthService>(create: (_) => FirebaseAuthService()),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<MotorcycleProvider>(
          create: (_) => MotorcycleProvider(WikipediaService()),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(DatabaseService()),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'KlasikMotor 3011',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ThemeProvider>().mode,
          initialRoute: AppRoutes.splash,
          routes: {
            AppRoutes.splash: (_) => const SplashPage(),
            AppRoutes.auth: (_) => const AuthGate(),
            AppRoutes.register: (_) => const RegisterPage(),
          },
        ),
      ),
    );
  }
}
