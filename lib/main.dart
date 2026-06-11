import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

/// GLOBAL FONT SCALE CONTROLLER
class FontSizeController extends ChangeNotifier {
  double _scale = 1.0;

  double get scale => _scale;

  Future<void> loadFontScale() async {
    final prefs = await SharedPreferences.getInstance();
    _scale = prefs.getDouble('font_scale') ?? 1.0;
    notifyListeners();
  }

  Future<void> setScale(double value) async {
    _scale = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_scale', value);
  }
}

final fontController = FontSizeController();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// INIT LOCALE INDONESIA
  await initializeDateFormatting('id_ID', null);

  /// LOAD FONT TERSIMPAN
  await fontController.loadFontScale();

  /// SUPABASE
  await Supabase.initialize(
    url: 'https://vctrepsahifhukukiwog.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZjdHJlcHNhaGlmaHVrdWtpd29nIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMwMjk0NzksImV4cCI6MjA4ODYwNTQ3OX0.ARNZAwNM_dMkfsv0iCHZbUl6LRRa0mRRRy50WMI5quk',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: fontController,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Smart Inspection',

          /// LOCALIZATION
          locale: const Locale('id', 'ID'),

          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          supportedLocales: const [
            Locale('id', 'ID'),
            Locale('en', 'US'),
          ],

          routes: {
            '/login': (context) => const LoginScreen(),
            '/dashboard': (context) => const DashboardScreen(),
          },

          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(
                textScaleFactor: fontController.scale,
              ),
              child: child!,
            );
          },

          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}