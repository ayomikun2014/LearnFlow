import 'dart:async';

import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/screens/auth/onboading_screen.dart';

// First screen the user sees when opening the app, shows our logo then moves to onboarding
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Keeps track of the 3 second countdown so we can cancel it if needed
  late final Timer _navigationTimer;

  @override
  void initState() {
    // Wait 3 seconds, then replace the splash screen with the onboarding screen
    _navigationTimer = Timer(Duration(seconds: 3), () {
      // Make sure this screen is still open before trying to navigate
      if (!mounted) return;

      Navigator.pushReplacement(
        (context),
        MaterialPageRoute(builder: (context) => OnBoardingScreen()),
      );
    });
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the timer when leaving this screen so it doesn't leak memory
    _navigationTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        // Smooth dark navy to teal gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.55, 1.0],
            colors: [
              AppColors.darkBackground, // Deep navy at the top left
              Color(0xFF0F3D4C), // Mid teal blend in the middle
              AppColors.primary, // Brand teal at the bottom right
            ],
          ),
        ),
        child: Stack(
          children: [
            // Soft decorative circle in the top right corner
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withAlpha(6),
                ),
              ),
            ),
            // Soft decorative circle in the bottom left corner
            Positioned(
              bottom: -100,
              left: -70,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withAlpha(8),
                ),
              ),
            ),

            // Center content (logo, app name, tagline, and loading spinner)
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Glowing round badge holding our animated LearnFlow logo gif
                    Container(
                      width: 100,
                      height: 100,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.darkBackground.withValues(alpha: 0.45),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                        boxShadow: [
                          // Wide soft glow around the badge
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.25),
                            blurRadius: 48,
                            spreadRadius: 8,
                          ),
                          // Closer teal glow right behind the circle
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/animation/learnflow_logo.gif',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    // App name
                    const Text(
                      'LearnFlow',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Short app tagline right under the name
                    Text(
                      'Master your craft, step by step',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.65),
                        fontSize: 14,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Small loading spinner while the user waits
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
