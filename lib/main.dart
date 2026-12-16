import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/constants/dashboard_theme.dart';
import 'package:learnflow/screens/auth/login_screen.dart';
//import 'package:learnflow/screens/auth/splash_screen.dart';

// App starts running from here
void main() {
  runApp(const MyApp());
}

// Main root widget for the whole LearnFlow app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the app whenever the user flips light/dark mode on the dashboard
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          // Hide the red "DEBUG" banner at the top right corner
          debugShowCheckedModeBanner: false,
          title: 'LearnFlow',
          themeMode: mode,
          // Set up the overall app colors using our brand primary color
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.dark,
            ),
          ),
          // First screen the user sees when they open the app
          home: const LoginScreen(),
        );
      },
    );
  }
}
