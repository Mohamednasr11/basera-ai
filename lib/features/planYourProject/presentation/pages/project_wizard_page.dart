import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../cubit/plan_your_project_cubit.dart';
import '../cubit/wizard_cubit.dart';
import '../cubit/wizard_state.dart';
import '../widgets/wizard/wizard_step1_basics_widget.dart';
import '../widgets/wizard/wizard_step2_product_widget.dart';
import '../widgets/wizard/wizard_step3_market_widget.dart';
import '../widgets/wizard/wizard_step4_finance_widget.dart';
import '../widgets/wizard/wizard_step5_validation_widget.dart';
import '../widgets/wizard/wizard_step6_review_widget.dart';

class CompetitorEntry {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController urlController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  void dispose() {
    nameController.dispose();
    priceController.dispose();
    urlController.dispose();
    notesController.dispose();
  }
}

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
  final _projectNameController = TextEditingController(text: 'معداتك');
  final _audienceDescriptionController = TextEditingController(text: 'كل ما هو له متعلق بمجال الجيم');
  final _productNameController = TextEditingController(text: 'بروتين طبيعي');
  final _productDescriptionController = TextEditingController(text: 'بروتين طبيعي جامد جدا فيه 100 جرام بروتين');
  final _differentiatorController = TextEditingController(text: 'مستخلص من مواد طبيعية');
  final _painStoryController = TextEditingController(text: 'السعر عالي التكلفة وغير متوفر في مصر وصعب الوصول');
  final List<CompetitorEntry> _competitors = [CompetitorEntry()];
  final _sellingPriceController = TextEditingController(text: '0');
  final _unitCostController = TextEditingController(text: '0');
  final _marketingBudgetController = TextEditingController(text: '0');
  final _warrantyMonthsController = TextEditingController(text: '0');
  final _followersController = TextEditingController(text: '0');

  @override
  void dispose() {
    _projectNameController.dispose();
    _audienceDescriptionController.dispose();
    _productNameController.dispose();
    _productDescriptionController.dispose();
    _differentiatorController.dispose();
    _painStoryController.dispose();
    for (var c in _competitors) {
      c.dispose();
    }
    _sellingPriceController.dispose();
    _unitCostController.dispose();
    _marketingBudgetController.dispose();
    _warrantyMonthsController.dispose();
    _followersController.dispose();
    super.dispose();
  }

  void _submitStep(BuildContext context, WizardState state) {
    final cubit = context.read<PlanYourProjectCubit>();
    final activeStep = state.activeStep;

    if (activeStep == 1) {
      cubit.submitStep(
        step: 1,
        stepProfile: {
          'project_name': _projectNameController.text.trim(),
          'stage': state.selectedStage,
          'audience_segments': state.selectedAudienceSegments,
          'audience_description': _audienceDescriptionController.text.trim(),
        },
      );
    } else if (activeStep == 2) {
      cubit.submitStep(
        step: 2,
        stepProfile: {
          'name': _productNameController.text.trim(),
          'description': _productDescriptionController.text.trim(),
          'differentiator': _differentiatorController.text.trim(),
          'pain_points': state.selectedPainPoints,
          'pain_story': _painStoryController.text.trim(),
        },
      );
    } else if (activeStep == 3) {
      final compsList = _competitors.map((c) {
        final priceNum = double.tryParse(c.priceController.text.trim());
        return {
          'name': c.nameController.text.trim(),
          'price': priceNum,
          if (c.urlController.text.isNotEmpty) 'url': c.urlController.text.trim(),
          if (c.notesController.text.isNotEmpty) 'notes': c.notesController.text.trim(),
        };
      }).where((c) => (c['name'] as String).isNotEmpty).toList();

      cubit.submitStep(
        step: 3,
        stepProfile: {
          'demand_strength': state.selectedDemandStrength,
          'competitors': compsList,
        },
      );
    } else if (activeStep == 4) {
      if (state.numbersUnknown) {
        cubit.submitStep(
          step: 4,
          stepProfile: {
            'selling_price': null,
            'unit_cost': null,
            'marketing_budget': null,
            'numbers_unknown': true,
            'currency': 'EGP',
          },
        );
      } else {
        final sell = double.tryParse(_sellingPriceController.text.trim());
        final cost = double.tryParse(_unitCostController.text.trim());
        final mkt = double.tryParse(_marketingBudgetController.text.trim());
        cubit.submitStep(
          step: 4,
          stepProfile: {
            'selling_price': sell,
            'unit_cost': cost,
            'marketing_budget': mkt,
            'numbers_unknown': false,
            'currency': 'EGP',
          },
        );
      }
    } else if (activeStep == 5) {
      final warranty = int.tryParse(_warrantyMonthsController.text.trim()) ?? 0;
      final followers = int.tryParse(_followersController.text.trim()) ?? 0;
      cubit.submitStep(
        step: 5,
        stepProfile: {
          'tested_with_customers': state.selectedTestedWithCustomers,
          'online_only': state.selectedOnlineOnly,
          'warranty_months': warranty,
          'followers': followers,
          'confidence': state.selectedConfidence,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<WizardCubit, WizardState>(
        builder: (context, wizardState) {
          final activeStep = wizardState.activeStep;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textPrimary),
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
                  child: Column(
                    children: [
                      if (activeStep <= 5)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(5, (index) {
                              final stepNum = index + 1;
                              final isDone = stepNum < activeStep;
                              final isCurrent = stepNum == activeStep;
                              return Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isCurrent || isDone ? AppColors.primary : AppColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isCurrent || isDone ? AppColors.primary : AppColors.border),
                                ),
                                child: Center(
                                  child: isDone
                                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                                      : Text(
                                          '$stepNum',
                                          style: TextStyle(
                                            color: isCurrent ? Colors.white : AppColors.textMuted,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                ),
                              );
                            }),
                          ),
                        ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          child: _buildActiveStepBody(context, activeStep),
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
                              _submitStep(context, wizardState);
                            } else {
                              Navigator.of(context).pushNamed(AppRouter.dataQualityPage);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveStepBody(BuildContext context, int activeStep) {
    switch (activeStep) {
      case 1:
        return WizardStep1BasicsWidget(
          projectNameController: _projectNameController,
          audienceDescriptionController: _audienceDescriptionController,
        );
      case 2:
        return WizardStep2ProductWidget(
          productNameController: _productNameController,
          productDescriptionController: _productDescriptionController,
          differentiatorController: _differentiatorController,
          painStoryController: _painStoryController,
        );
      case 3:
        return WizardStep3MarketWidget(
          competitors: _competitors,
          onAddCompetitor: () => setState(() => _competitors.add(CompetitorEntry())),
          onDeleteCompetitor: (idx) => setState(() => _competitors.removeAt(idx)),
          onChanged: () => setState(() {}),
        );
      case 4:
        return WizardStep4FinanceWidget(
          sellingPriceController: _sellingPriceController,
          unitCostController: _unitCostController,
          marketingBudgetController: _marketingBudgetController,
        );
      case 5:
        return WizardStep5ValidationWidget(
          warrantyMonthsController: _warrantyMonthsController,
          followersController: _followersController,
        );
      case 6:
        return WizardStep6ReviewWidget(
          projectNameController: _projectNameController,
          audienceDescriptionController: _audienceDescriptionController,
          productNameController: _productNameController,
          differentiatorController: _differentiatorController,
          painStoryController: _painStoryController,
          competitors: _competitors,
          sellingPriceController: _sellingPriceController,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
