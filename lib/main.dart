/// Coffee Pick App - Main Entry Point
///
/// A coffee ordering application built with Clean Architecture.
///
/// **Architecture Overview:**
/// - Domain Layer: Entities, Repository Interfaces, Use Cases
/// - Data Layer: Models, Data Sources, Repository Implementations
/// - Presentation Layer: BLoCs/Cubits, Pages, Widgets
/// - Core Layer: DI, Network, Database, Constants, Errors
library;

import 'package:flutter/material.dart';

import 'core/di/injection_container.dart';
import 'presentation/pages/home_page.dart';

/// Application entry point.
///
/// Sets up dependency injection before running the app.
void main() async {
  // Ensure Flutter bindings are initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  // This must be called before runApp() to ensure all dependencies are available
  await setupDependencies();

  // Run the application
  runApp(const CoffeePickApp());
}

/// Root widget of the Coffee Pick application.
///
/// Configures the MaterialApp with theme, routes, and home page.
class CoffeePickApp extends StatelessWidget {
  const CoffeePickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Pick',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Modern Material 3 design
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6F4E37), // Coffee brown
          brightness: Brightness.light,
        ),
        // Custom app bar theme
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        // Card theme for menu items
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        // Button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6F4E37),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      // Home page - will be integrated with BLoC later
      home: const HomePage(),
    );
  }
}
