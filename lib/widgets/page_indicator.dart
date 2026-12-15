import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';

// Little dot indicator under the onboarding slides so the user knows which page they are on
class PageIndicator extends StatelessWidget {
  final int currentIndex;
  final int totalPages;
  const PageIndicator({
    super.key,
    required this.currentIndex,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .center,
      // Build one dot for every onboarding page
      children: List.generate(totalPages, (index) {
        final isActive = currentIndex == index;
        // Smoothly stretch the active dot into a pill shape
        return AnimatedContainer(
          duration: (Duration(milliseconds: 300)),
          margin: EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 9,
          height: 9,
          decoration: BoxDecoration(
            // Active dot uses our main teal, others use blue
            color: isActive ? AppColors.primary : AppColors.secondary,
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}
