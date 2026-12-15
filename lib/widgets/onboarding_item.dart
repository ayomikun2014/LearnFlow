import 'package:flutter/material.dart';
import 'package:learnflow/constants/app_colors.dart';
import 'package:learnflow/constants/onboarding_data.dart';

// Layout for a single onboarding slide (icon badge, image card, title, and description)
class OnboardingItem extends StatelessWidget {
  final OnboardingData data;
  const OnboardingItem({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Small round icon badge at the top of the slide
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Icon(data.icon, color: AppColors.secondary, size: 28),
          ),
          const SizedBox(height: 24),

          // Main illustration sitting inside a clean white card with soft shadow
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkBackground.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Image.asset(data.image, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 32),

          // Big bold heading for the slide
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.2,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),

          // Short description text under the heading
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.55,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
