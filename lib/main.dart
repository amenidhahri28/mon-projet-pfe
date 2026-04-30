import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';
import 'providers/theme_provider.dart';

// ❌ Supprimé l'import de model_service (plus utilisé)
// import 'services/model_service.dart';

void main() async {
  // obligatoire pour async avant runApp
  WidgetsFlutterBinding.ensureInitialized();

  // ❌ Supprimé le chargement du modèle TFLite
  // await ModelService.loadModel();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'AgriSmart',
      debugShowCheckedModeBanner: false,

      // thèmes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,

      // langue
      locale: Locale(themeProvider.language),
      supportedLocales: const [
        Locale('fr', ''),
        Locale('en', ''),
      ],

      // traduction
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // page initiale
      home: const SplashScreen(),
    );
  }
}