import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/plan_your_project_cubit.dart';
import '../cubit/wizard_cubit.dart';
import '../cubit/wizard_state.dart';
import '../widgets/wizard/wizard_active_step_content_widget.dart';
import '../widgets/wizard/wizard_form_controllers.dart';
import '../widgets/wizard/wizard_progress_bar_widget.dart';

export '../widgets/wizard/wizard_form_controllers.dart' show CompetitorEntry;

class ProjectWizardPage extends StatelessWidget {
  const ProjectWizardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WizardCubit>(
      create: (_) => WizardCubit(),
      child: const _ProjectWizardView(),
    );
  }
}

class _ProjectWizardView extends StatefulWidget {
  const _ProjectWizardView();

  @override
  State<_ProjectWizardView> createState() => _ProjectWizardViewState();
}

class _ProjectWizardViewState extends State<_ProjectWizardView> {
  final _controllers = WizardFormControllers();

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<WizardCubit, WizardState>(
        builder: (context, wizardState) {
          final activeStep = wizardState.activeStep;

          return Scaffold(
            backgroundColor: context.backgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: context.textPrimaryColor),
                onPressed: () {
                  if (activeStep > 1) {
                    context.read<WizardCubit>().previousStep();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
              title: Text(
                activeStep <= 5 ? 'الخطوة $activeStep من 5' : 'الخطوة الأخيرة',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              centerTitle: true,
            ),
            body: BlocConsumer<PlanYourProjectCubit, PlanYourProjectState>(
              listener: (context, state) {
                if (state is PlanYourProjectStepState) {
                  context.read<WizardCubit>().nextStep();
                } else if (state is PlanYourProjectErrorState) {
                  ShowToast.showToastErrorTop(message: state.message, context: context);
                }
              },
              builder: (context, state) {
                final isLoading = state is PlanYourProjectLoadingState;
                return SafeArea(
                  child: ResponsiveBody(
                    maxWidth: 840,
                    child: Column(
                      children: [
                        WizardProgressBarWidget(activeStep: activeStep),

                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            child: WizardActiveStepContentWidget(
                              activeStep: activeStep,
                              controllers: _controllers,
                              onAddCompetitor: () => setState(() => _controllers.competitors.add(CompetitorEntry())),
                              onDeleteCompetitor: (idx) => setState(() => _controllers.competitors.removeAt(idx)),
                              onChanged: () => setState(() {}),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: AppButton(
                            text: activeStep == 5
                                ? 'مراجعة الخطة  ←'
                                : (activeStep == 6 ? 'فحص جودة البيانات  ←' : 'حفظ والمتابعة  ←'),
                            isLoading: isLoading,
                            onPressed: () {
                              if (activeStep <= 5) {
                                _controllers.submitStep(
                                  activeStep: activeStep,
                                  cubit: context.read<PlanYourProjectCubit>(),
                                  state: wizardState,
                                  context: context,
                                );
                              } else {
                                Navigator.of(context).pushNamed(AppRouter.dataQualityPage);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
