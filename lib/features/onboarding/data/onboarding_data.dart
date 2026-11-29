import 'package:flutter/material.dart';

import '../models/onboarding_slide_model.dart';

class OnboardingData {
  OnboardingData._();

  static const List<OnboardingSlide> slides = [
    OnboardingSlide(
      tag: 'اكتشف الفرصة',
      title: 'حوّل فكرتك إلى فرصة واضحة',
      subtitle: 'حلّل منتجات اللياقة والسوق قبل ما تبدأ الاستثمار.',
      centerIcon: Icons.search_rounded,
    ),
    OnboardingSlide(
      tag: 'افهم السوق',
      title: 'شوف الصورة كاملة',
      subtitle: 'تعرّف على المنافسين، احتياجات العملاء، والفرص المتاحة.',
      centerIcon: Icons.show_chart_rounded,
    ),
    OnboardingSlide(
      tag: 'ابدأ بثقة',
      title: 'خطة عملية لخطوتك الجاية',
      subtitle: 'احصل على خطة عمل وتوصيات ذكية تساعدك تاخد قرار أفضل.',
      centerIcon: Icons.rocket_launch_rounded,
    ),
  ];
}