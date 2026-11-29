import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/localization/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';

class BasseraApp extends StatelessWidget {
  const BasseraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بصيرة - Bassera AI',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      locale: AppLocalizations.arabicLocale,
      supportedLocales: AppLocalizations.supportedLocales,

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      onGenerateRoute: AppRouter.onGenerateRoute,
      home: const OnboardingPage(),
    );
  }
}