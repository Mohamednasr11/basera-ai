import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/plan_your_project_cubit.dart';
import '../widgets/data_mode_selection_widget.dart';
import '../widgets/field_selection_widget.dart';
import '../widgets/goal_selection_widget.dart';

class ProjectSetupPage extends StatefulWidget {
  const ProjectSetupPage({super.key});

  @override
  State<ProjectSetupPage> createState() => _ProjectSetupPageState();
}

class _ProjectSetupPageState extends State<ProjectSetupPage> {
  final PageController _pageController = PageController();
  int _currentStepIndex = 0;

  String _selectedFieldId = 'gym_equipment';
  final List<String> _selectedGoalIds = ['competitor_analysis', 'market_opportunities'];
  String _selectedDataMode = 'collecting';

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStepIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Step 3 completed -> Trigger POST /api/v1/projects
      context.read<PlanYourProjectCubit>().initProject(fieldId: _selectedFieldId);
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  String get _buttonText {
    if (_currentStepIndex == 0) return 'التالي  ←';
    if (_currentStepIndex == 1) return 'ابتدأ مع بصيرة  ←';
    return 'ابدأ خطوة بخطوة  ←';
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textPrimary),
            onPressed: _previousStep,
          ),
          title: Text(
            'إعداد المشروع (${_currentStepIndex + 1}/3)',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Step Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_currentStepIndex + 1) / 3,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 4,
                  ),
                ),
              ),

              // PageView Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentStepIndex = index;
                    });
                  },
                  children: [
                    // Step 1: Field Selection
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: FieldSelectionWidget(
                        selectedFieldId: _selectedFieldId,
                        onFieldSelected: (fieldId) {
                          setState(() {
                            _selectedFieldId = fieldId;
                          });
                        },
                      ),
                    ),

                    // Step 2: Goal Selection
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: GoalSelectionWidget(
                        selectedGoalIds: _selectedGoalIds,
                        onGoalToggled: (goalId) {
                          setState(() {
                            if (_selectedGoalIds.contains(goalId)) {
                              if (_selectedGoalIds.length > 1) {
                                _selectedGoalIds.remove(goalId);
                              }
                            } else {
                              _selectedGoalIds.add(goalId);
                            }
                          });
                        },
                      ),
                    ),

                    // Step 3: Data Mode Selection
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: DataModeSelectionWidget(
                        selectedDataMode: _selectedDataMode,
                        onDataModeSelected: (mode) {
                          setState(() {
                            _selectedDataMode = mode;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Sticky Action Button with BlocConsumer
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
                      text: _buttonText,
                      isLoading: state is PlanYourProjectLoadingState,
                      onPressed: _nextStep,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
