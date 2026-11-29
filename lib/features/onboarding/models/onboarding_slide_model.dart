import 'package:flutter/material.dart';

class OnboardingSlide {
  final String tag;
  final String title;
  final String subtitle;
  final IconData centerIcon;

  const OnboardingSlide({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.centerIcon,
  });
}