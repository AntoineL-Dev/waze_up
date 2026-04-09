import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  // Assurer que les widgets sont initialisés
  WidgetsFlutterBinding.ensureInitialized();

  // Charger les variables d'environnement (pour la clé API)
  await dotenv.load(fileName: ".env");

  // Initialiser le service de stockage local
  await StorageService.init();

  await SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp],
  );

  // Initialiser les données de localisation pour les formats de date français
  await initializeDateFormatting('fr_FR');

  await NotificationService.instance.initialise();

  final storageService = StorageService();
  final isFirstLaunch = storageService.isFirstLaunch();

  ErrorWidget.builder =
      (FlutterErrorDetails details) => const SizedBox.shrink();
  RenderErrorBox.backgroundColor = Colors.transparent;
  RenderErrorBox.textStyle =
      ui.TextStyle(color: Colors.transparent, fontSize: 0.1);

  runApp(WazeUpApp(isFirstLaunch: isFirstLaunch));
}

class WazeUpApp extends StatelessWidget {
  const WazeUpApp({Key? key, required this.isFirstLaunch}) : super(key: key);

  final bool isFirstLaunch;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WazeUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          background: AppColors.darkBackground,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ).apply(
          bodyColor: AppColors.white,
          displayColor: AppColors.white,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.white,
          titleTextStyle: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.white),
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surface,
          contentTextStyle: GoogleFonts.poppins(color: AppColors.white),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.pink,
            foregroundColor: AppColors.white,
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.pink,
          foregroundColor: AppColors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          hintStyle:
              GoogleFonts.poppins(color: AppColors.white.withOpacity(0.6)),
          labelStyle: GoogleFonts.poppins(color: AppColors.accent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.accent),
          ),
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: AppColors.surface,
          hourMinuteTextColor: AppColors.white,
          hourMinuteColor: AppColors.primary.withOpacity(0.6),
          dayPeriodTextColor: AppColors.accentSoft,
          dayPeriodColor: AppColors.primary,
          dialHandColor: AppColors.pink,
          dialBackgroundColor: AppColors.surfaceHighlight,
          dialTextColor: AppColors.white,
          entryModeIconColor: AppColors.accent,
          helpTextStyle:
              GoogleFonts.poppins(color: AppColors.accentSoft, fontSize: 14),
        ),
      ),
      home: isFirstLaunch ? const WelcomeScreen() : const HomeScreen(),
    );
  }
}
