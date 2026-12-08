import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/di/injection_container.dart';
import 'core/localization/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/analysis/presentation/cubit/analysis_cubit.dart';
import 'features/authentication/presentation/cubit/auth_cubit.dart';
import 'features/authentication/presentation/cubit/auth_state.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/dataQuality/presentation/cubit/data_quality_cubit.dart';
import 'features/meta/presentation/cubit/meta_cubit.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import 'features/saved_projects/presentation/cubit/saved_projects_cubit.dart';

class BasseraApp extends StatelessWidget {
  const BasseraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
        BlocProvider<MetaCubit>(create: (_) => sl<MetaCubit>()..fetchMeta()),
        BlocProvider<PlanYourProjectCubit>(create: (_) => sl<PlanYourProjectCubit>()),
        BlocProvider<DataQualityCubit>(create: (_) => sl<DataQualityCubit>()),
        BlocProvider<AnalysisCubit>(create: (_) => sl<AnalysisCubit>()),
        BlocProvider<SavedProjectsCubit>(create: (_) => sl<SavedProjectsCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'بصيرة - Bassera AI',
            debugShowCheckedModeBanner: false,

            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,

            locale: AppLocalizations.arabicLocale,
            supportedLocales: AppLocalizations.supportedLocales,

            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            onGenerateRoute: AppRouter.onGenerateRoute,
            home: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticatedState) {
                  return const DashboardPage();
                }
                return const OnboardingPage();
              },
            ),
          );
        },
      ),
    );
  }
}
