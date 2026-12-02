import 'package:flutter/material.dart';
import '../../features/analysis/presentation/pages/analysis_results_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/sign_up_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dataQuality/presentation/pages/data_quality_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/planYourProject/presentation/pages/project_setup_page.dart';
import '../../features/planYourProject/presentation/pages/project_wizard_page.dart';

class AppRouter {
  static const String onboarding = '/onboarding';
  static const String dashboard = '/dashboard';
  static const String signUp = '/signUp';
  static const String login = '/login';
  static const String projectSetup = '/projectSetup';
  static const String campaignStep = '/campaignStep';
  static const String dataQualityPage = '/dataQualityPage';
  static const String analysisResultsPage = '/analysisResultsPage';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());
      case projectSetup:
        return MaterialPageRoute(builder: (_) => const ProjectSetupPage());
      case campaignStep:
        return MaterialPageRoute(builder: (_) => const ProjectWizardPage());
      case dataQualityPage:
        return MaterialPageRoute(builder: (_) => const DataQualityPage());
      case analysisResultsPage:
        return MaterialPageRoute(builder: (_) => const AnalysisResultsPage());
      default:
        return MaterialPageRoute(
          builder: (_) => const OnboardingPage(),
        );
    }
  }
}
