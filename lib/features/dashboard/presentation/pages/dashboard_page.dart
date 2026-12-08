import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/apple_bottom_nav.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../saved_projects/domain/entities/saved_project_entity.dart';
import '../../../saved_projects/presentation/cubit/saved_projects_cubit.dart';
import '../../../saved_projects/presentation/pages/saved_projects_page.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/dashboard_header_widget.dart';
import '../widgets/dashboard_hero_banner_widget.dart';
import '../widgets/dashboard_last_activity_widget.dart';
import '../widgets/dashboard_tools_grid_widget.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (_) => DashboardCubit(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  static const List<Widget> _pages = [
    _HomeTabContent(),
    SavedProjectsPage(),
    ProfilePage(),
  ];
  final String user = 'assets/icons/user.json';
  final String plans = 'assets/icons/my_plans.json';
  final String dashboard = 'assets/icons/Home Icon Loading.json';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocSelector<DashboardCubit, DashboardState, int>(
        selector: (state) => state.selectedTabIndex,
        builder: (context, selectedTabIndex) {
          return Scaffold(
            backgroundColor: context.backgroundColor,
            extendBody: true,
            body: IndexedStack(
              index: selectedTabIndex,
              children: _pages,
            ),
            bottomNavigationBar: AppleBottomNav(
              currentIndex: selectedTabIndex,
              onTap: (index) => context.read<DashboardCubit>().selectTab(index),
              items: [
                AppleNavItem(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_filled,
                  label: 'الرئيسية',
                  sfSymbolName: 'house.fill',
                  lottieAsset: dashboard,
                ),
                AppleNavItem(
                  icon: Icons.folder_outlined,
                  selectedIcon: Icons.folder_open_rounded,
                  label: 'خططي',
                  sfSymbolName: 'folder.fill',
                  lottieAsset: plans,
                ),
                AppleNavItem(
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person_rounded,
                  label: 'حسابي',
                  sfSymbolName: 'person.fill',
                  lottieAsset: user,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeTabContent extends StatelessWidget {
  const _HomeTabContent();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveBody(
        maxWidth: 840,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardHeaderWidget(),
              const SizedBox(height: 12),

              BlocBuilder<SavedProjectsCubit, SavedProjectsState>(
                builder: (context, state) {
                  if (state is SavedProjectsLoadingState) {
                    return const Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: Row(
                        children: [
                          AppShimmer(width: 130, height: 28, borderRadius: 12),
                          SizedBox(width: 8),
                          AppShimmer(width: 48, height: 20, borderRadius: 6),
                        ],
                      ),
                    );
                  }

                  final projects = (state is SavedProjectsLoadedState)
                      ? state.projects
                      : <SavedProjectEntity>[];

                  if (projects.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final activeProject = projects.first;
                  final isDraft = activeProject.status == 'draft';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: context.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: context.appBorderColor),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.store_rounded, size: 16, color: context.textSecondaryColor),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    activeProject.projectName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: context.textPrimaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            context.read<PlanYourProjectCubit>().currentProjectId = activeProject.id;
                            if (isDraft) {
                              Navigator.of(context).pushNamed(AppRouter.campaignStep);
                            } else {
                              Navigator.of(context).pushNamed(AppRouter.analysisResultsPage);
                            }
                          },
                          child: Text(
                            isDraft ? 'تعديل' : 'عرض التقرير',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              DashboardHeroBannerWidget(
                onStartNewWizard: () => Navigator.of(context).pushNamed(AppRouter.projectSetup),
              ),
              const SizedBox(height: 28),

              DashboardToolsGridWidget(
                onStartNewWizard: () => Navigator.of(context).pushNamed(AppRouter.projectSetup),
              ),
              const SizedBox(height: 28),

              DashboardLastActivityWidget(
                onViewAll: () => context.read<DashboardCubit>().selectTab(1),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
