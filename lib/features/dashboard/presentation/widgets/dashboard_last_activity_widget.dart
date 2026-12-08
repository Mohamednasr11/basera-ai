import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../../../saved_projects/domain/entities/saved_project_entity.dart';
import '../../../saved_projects/presentation/cubit/saved_projects_cubit.dart';

class DashboardLastActivityWidget extends StatelessWidget {
  final VoidCallback onViewAll;

  const DashboardLastActivityWidget({
    super.key,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavedProjectsCubit, SavedProjectsState>(
      builder: (context, state) {
        if (state is SavedProjectsLoadingState) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppShimmer(width: 100, height: 18, borderRadius: 6),
              SizedBox(height: 12),
              CardSkeletonLoader(count: 1),
            ],
          );
        }

        final projects = (state is SavedProjectsLoadedState) ? state.projects : <SavedProjectEntity>[];

        if (projects.isEmpty) {
          return const SizedBox.shrink();
        }

        final lastProject = projects.first;
        final isAnalyzed = lastProject.status == 'analyzed';

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'آخر نشاط',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heading2.copyWith(fontSize: 18, color: context.textPrimaryColor),
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  child: const Text(
                    'عرض الكل',
                    style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            GestureDetector(
              onTap: () {
                context.read<PlanYourProjectCubit>().currentProjectId = lastProject.id;
                if (isAnalyzed) {
                  Navigator.of(context).pushNamed(AppRouter.analysisResultsPage);
                } else {
                  Navigator.of(context).pushNamed(AppRouter.campaignStep);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.appBorderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isAnalyzed
                            ? (context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5))
                            : (context.isDarkMode ? const Color(0xFF1E3A8A) : AppColors.primaryLight),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isAnalyzed ? Icons.analytics_outlined : Icons.edit_document,
                        color: isAnalyzed ? const Color(0xFF10B981) : AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastProject.projectName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAnalyzed ? 'مشروع مكتمل التقييم' : 'مسودة قيد الإعداد',
                            style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: context.textSecondaryColor),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
