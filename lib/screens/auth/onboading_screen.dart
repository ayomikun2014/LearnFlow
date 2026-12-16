import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/constants/onboarding_data.dart';
import 'package:learnflow/screens/auth/login_screen.dart';
import 'package:learnflow/widgets/custom_button.dart';
import 'package:learnflow/widgets/onboarding_item.dart';
import 'package:learnflow/widgets/page_indicator.dart';

// Intro walkthrough screen that lets new users swipe through what the app does
class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  // Controls the PageView so our Next button can slide to the next page
  final PageController _pageController = PageController();

  // Tracks which onboarding slide is currently on screen
  int currentIndex = 0;

  // Quick helper to check if the user is on the very last slide
  bool get _isLastPage => currentIndex == onboardingPage.length - 1;

  @override
  void dispose() {
    // Always dispose controllers when the screen closes
    _pageController.dispose();
    super.dispose();
  }

  // Runs when the user taps the main button (goes to next slide or finishes)
  void _nextPage() {
    if (_isLastPage) {
      _finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Runs when onboarding is done or skipped (will go to Login page once built)
  void _finishOnboarding() {
    Navigator.pushReplacement(
      context,
      (MaterialPageRoute(builder: (context) => LoginScreen())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button at the top right (hidden once you reach the last page)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextButton(
                  onPressed: _isLastPage ? null : _finishOnboarding,
                  child: Text(
                    _isLastPage ? '' : 'Skip',
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            // Swipeable area showing each onboarding slide
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingPage.length,
                onPageChanged: (index) {
                  // Update the active dot and button label whenever the user swipes
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return OnboardingItem(data: onboardingPage[index]);
                },
              ),
            ),
            // Progress dots showing how many pages there are
            PageIndicator(
              currentIndex: currentIndex,
              totalPages: onboardingPage.length,
            ),
            const SizedBox(height: 24),
            // Main action button at the bottom ("Next" or "Get Started" on the last slide)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: CustomButton(
                text: _isLastPage ? 'Get Started' : 'Next',
                icon: _isLastPage ? null : Icons.arrow_forward_rounded,
                onPressed: _nextPage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
