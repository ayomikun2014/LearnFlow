import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/screens/splash_screen.dart';

// App starts running from here
void main() {
  runApp(const MyApp());
}

// Main root widget for the whole LearnFlow app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Hide the red "DEBUG" banner at the top right corner
      debugShowCheckedModeBanner: false,
      title: 'LearnFlow',
      // Set up the overall app colors using our brand primary color
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: .fromSeed(seedColor: AppColors.primary),
      ),
      // First screen the user sees when they open the app
      home: const SplashScreen(),
    );
  }
}
