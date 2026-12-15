import 'package:flutter/material.dart';

// Simple model that holds the image, title, description, and icon for each slide
class OnboardingData {
  final String image;
  final String title;
  final String description;
  final IconData icon;

  OnboardingData({
    required this.image,
    required this.title,
    required this.description,
    required this.icon,
  });
}

// All the onboarding slides we loop through inside the PageView
List<OnboardingData> onboardingPage = [
  OnboardingData(
    image: 'assets/images/onboarding_1.png',
    title: 'Learn Anywhere',
    description: 'Access your learning materia anywhere and anytimes',
    icon: Icons.menu_open_rounded,
  ),
  OnboardingData(
    image: 'assets/images/onboarding_1.png',
    title: 'Learn Anywhere',
    description: 'Access your learning materia anywhere and anytimes',
    icon: Icons.menu_open_rounded,
  ),
  OnboardingData(
    image: 'assets/images/onboarding_2.png',
    title: 'build Your Skill',
    description: 'Access your learning materia anywhere and anytimes',
    icon: Icons.auto_awesome_rounded,
  ),
  OnboardingData(
    image: 'assets/images/onboarding_3.png',
    title: 'Archieve More',
    description: 'Access your learning materia anywhere and anytimes',
    icon: Icons.emoji_events_rounded,
  ),
];
