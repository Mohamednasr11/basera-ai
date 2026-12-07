import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/field_catalog_helper.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/saved_projects_cubit.dart';
import '../widgets/saved_project_item_card_widget.dart';
import '../widgets/saved_projects_filter_chips_widget.dart';
import '../widgets/saved_projects_info_banner_widget.dart';

class SavedProjectsPage extends StatefulWidget {
  const SavedProjectsPage({super.key});

  @override
  State<SavedProjectsPage> createState() => _SavedProjectsPageState();
}

class _SavedProjectsPageState extends State<SavedProjectsPage> {
  @override
  void initState() {
    super.initState();
    context.read<SavedProjectsCubit>().fetchSavedProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Column(
            children: [
              Text(
                'على هذا الجهاز',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'خططي',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: BlocConsumer<SavedProjectsCubit, SavedProjectsState>(
          listener: (context, state) {
            if (state is SavedProjectsErrorState) {
              ShowToast.showToastErrorTop(message: state.message, context: context);
            }
          },
          builder: (context, state) {
            if (state is SavedProjectsLoadingState) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: CardSkeletonLoader(count: 3),
              );
            }

            if (state is SavedProjectsErrorState && state.previousProjects.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 54, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heading2.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<SavedProjectsCubit>().fetchSavedProjects();
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('إعادة المحاولة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final projects = (state is SavedProjectsLoadedState)
                ? state.filteredProjects
                : (state is SavedProjectsErrorState ? state.previousProjects : []);

            return SafeArea(
              child: ResponsiveBody(
                maxWidth: 840,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SavedProjectsInfoBannerWidget(),
                      const SizedBox(height: 16),

                      BlocSelector<SavedProjectsCubit, SavedProjectsState, int>(
                        selector: (s) => s.selectedFilterIndex,
                        builder: (context, filterIndex) {
                          return SavedProjectsFilterChipsWidget(
                            selectedIndex: filterIndex,
                            onFilterChanged: (index) {
                              context.read<SavedProjectsCubit>().setFilterIndex(index);
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      Expanded(
                        child: projects.isEmpty
                            ? Center(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.folder_off_outlined, size: 54, color: AppColors.textMuted),
                                      const SizedBox(height: 12),
                                      Text(
                                        'لا توجد خطط محفوظة حالياً',
                                        style: AppTextStyles.heading2.copyWith(fontSize: 16),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'أنشئ خطة جديدة وسيب لنا الباقي',
                                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 12),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(AppRouter.projectSetup);
                                        },
                                        icon: const Icon(Icons.add_rounded, size: 18),
                                        label: const Text('إنشاء خطة جديدة'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: projects.length,
                                itemBuilder: (context, index) {
                                  final p = projects[index];
                                  return SavedProjectItemCardWidget(
                                    key: ValueKey(p.id),
                                    id: p.id,
                                    name: p.projectName,
                                    field: FieldCatalogHelper.getFieldTitle(p.fieldId),
                                    status: p.status,
                                    updatedText: 'تم التحديث اليوم',
                                    onDelete: () {
                                      context.read<SavedProjectsCubit>().removeProject(p.id);
                                    },
                                    onTapAction: () {
                                      context.read<PlanYourProjectCubit>().currentProjectId = p.id;
                                      if (p.status == 'analyzed') {
                                        Navigator.of(context).pushNamed(AppRouter.analysisResultsPage);
                                      } else {
                                        Navigator.of(context).pushNamed(AppRouter.campaignStep);
                                      }
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
