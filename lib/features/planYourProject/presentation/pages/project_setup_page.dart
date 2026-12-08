import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/plan_your_project_cubit.dart';
import '../cubit/project_setup_cubit.dart';
import '../cubit/project_setup_state.dart';
import '../widgets/data_mode_selection_widget.dart';
import '../widgets/field_selection_widget.dart';
import '../widgets/goal_selection_widget.dart';

class ProjectSetupPage extends StatelessWidget {
  const ProjectSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProjectSetupCubit>(
      create: (_) => ProjectSetupCubit(),
      child: const _ProjectSetupView(),
    );
  }
}

class _ProjectSetupView extends StatefulWidget {
  const _ProjectSetupView();

  @override
  State<_ProjectSetupView> createState() => _ProjectSetupViewState();
}

class _ProjectSetupViewState extends State<_ProjectSetupView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep(BuildContext context, int currentStep, String fieldId) {
    if (currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.read<PlanYourProjectCubit>().initProject(fieldId: fieldId);
    }
  }

  void _previousStep(BuildContext context, int currentStep) {
    if (currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<ProjectSetupCubit, ProjectSetupState>(
        builder: (context, setupState) {
          final currentStepIndex = setupState.currentStepIndex;

          return Scaffold(
            backgroundColor: context.backgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: context.textPrimaryColor),
                onPressed: () => _previousStep(context, currentStepIndex),
              ),
              title: Text(
                'إعداد المشروع (${currentStepIndex + 1}/3)',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.textPrimaryColor,
                ),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: ResponsiveBody(
                maxWidth: 720,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (currentStepIndex + 1) / 3,
                          backgroundColor: context.appBorderColor,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          minHeight: 4,
                        ),
                      ),
                    ),

                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        onPageChanged: (index) => context.read<ProjectSetupCubit>().setStepIndex(index),
                        children: [
                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: FieldSelectionWidget(
                              selectedFieldId: setupState.selectedFieldId,
                              onFieldSelected: (fId) => context.read<ProjectSetupCubit>().selectField(fId),
                            ),
                          ),

                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: GoalSelectionWidget(
                              selectedGoalIds: setupState.selectedGoalIds,
                              onGoalToggled: (gId) => context.read<ProjectSetupCubit>().toggleGoal(gId),
                            ),
                          ),

                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: DataModeSelectionWidget(
                              selectedDataMode: setupState.selectedDataMode,
                              onDataModeSelected: (mode) => context.read<ProjectSetupCubit>().selectDataMode(mode),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: BlocConsumer<PlanYourProjectCubit, PlanYourProjectState>(
                        listener: (context, state) {
                          if (state is PlanYourProjectStepState) {
                            ShowToast.showToastSuccessTop(
                              message: 'تم إنشاء مشروعك بنجاح! جاري الانتقال للمعالج...',
                              context: context,
                            );
                            Navigator.of(context).pushReplacementNamed(AppRouter.campaignStep);
                          } else if (state is PlanYourProjectErrorState) {
                            ShowToast.showToastErrorTop(
                              message: state.message,
                              context: context,
                            );
                          }
                        },
                        builder: (context, state) {
                          return AppButton(
                            text: setupState.buttonText,
                            isLoading: state is PlanYourProjectLoadingState,
                            onPressed: () => _nextStep(context, currentStepIndex, setupState.selectedFieldId),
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
    );
  }
}
