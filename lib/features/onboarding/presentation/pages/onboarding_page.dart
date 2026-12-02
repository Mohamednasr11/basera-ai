import 'package:bassera_ai/core/routing/app_router.dart';
import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/onboarding_data.dart';
import '../widgets/bottom_bar_widget.dart';
import '../widgets/onboarding_header_widget.dart';
import '../widgets/page_view_widget.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  void _onNextPressed() {
    if (_currentIndex < OnboardingData.slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRouter.signUp);
    }
  }

  void _skip() {
    Navigator.of(context).pushReplacementNamed(AppRouter.signUp);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ResponsiveBody(
            child: Column(
              children: [
                OnboardingHeaderWidget(onSkip: _skip),
                Expanded(
                  child: PageViewWidget(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                  ),
                ),
                BottomBarWidget(
                  currentIndex: _currentIndex,
                  totalSlides: OnboardingData.slides.length,
                  onNextPressed: _onNextPressed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
