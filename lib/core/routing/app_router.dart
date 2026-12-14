import 'package:flutter/material.dart';
import '../../features/analysis/presentation/pages/analysis_results_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/sign_up_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dataQuality/presentation/pages/data_quality_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/planYourProject/presentation/pages/project_setup_page.dart';
import '../../features/planYourProject/presentation/pages/project_wizard_page.dart';
import '../LogoAnimationScreen/screen.dart';
import 'apple_page_router.dart';

class AppRouter {
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String signUp = '/signUp';
  static const String login = '/login';
  static const String projectSetup = '/projectSetup';
  static const String campaignStep = '/campaignStep';
  static const String dataQualityPage = '/dataQualityPage';
  static const String analysisResultsPage = '/analysisResultsPage';
  static const String animationPage = '/logoAnimationPage';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return ApplePageRouteBuilder(page: const OnboardingPage(), settings: settings);
      case signUp:
        return ApplePageRouteBuilder(page: const SignUpPage(), settings: settings);
      case login:
        return ApplePageRouteBuilder(page: const LoginPage(), settings: settings);
      case dashboard:
        return ApplePageRouteBuilder(page: const DashboardPage(), settings: settings);
      case projectSetup:
        return ApplePageRouteBuilder(page: const ProjectSetupPage(), settings: settings);
      case campaignStep:
        return ApplePageRouteBuilder(page: const ProjectWizardPage(), settings: settings);
      case dataQualityPage:
        return ApplePageRouteBuilder(page: const DataQualityPage(), settings: settings);
      case analysisResultsPage:
        return ApplePageRouteBuilder(page: const AnalysisResultsPage(), settings: settings);
      case animationPage:
        return ApplePageRouteBuilder(page: const ThisScreen(),settings:settings );
      default:
        return ApplePageRouteBuilder(page: const OnboardingPage(), settings: settings);
    }
  }
}
