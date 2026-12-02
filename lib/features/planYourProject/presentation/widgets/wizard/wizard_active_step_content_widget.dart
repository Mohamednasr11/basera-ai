import 'package:flutter/material.dart';
import 'wizard_form_controllers.dart';
import 'wizard_step1_basics_widget.dart';
import 'wizard_step2_product_widget.dart';
import 'wizard_step3_market_widget.dart';
import 'wizard_step4_finance_widget.dart';
import 'wizard_step5_validation_widget.dart';
import 'wizard_step6_review_widget.dart';

class WizardActiveStepContentWidget extends StatelessWidget {
  final int activeStep;
  final WizardFormControllers controllers;
  final VoidCallback onAddCompetitor;
  final ValueChanged<int> onDeleteCompetitor;
  final VoidCallback onChanged;

  const WizardActiveStepContentWidget({
    super.key,
    required this.activeStep,
    required this.controllers,
    required this.onAddCompetitor,
    required this.onDeleteCompetitor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    switch (activeStep) {
      case 1:
        return WizardStep1BasicsWidget(
          projectNameController: controllers.projectNameController,
          audienceDescriptionController: controllers.audienceDescriptionController,
        );
      case 2:
        return WizardStep2ProductWidget(
          productNameController: controllers.productNameController,
          productDescriptionController: controllers.productDescriptionController,
          differentiatorController: controllers.differentiatorController,
          painStoryController: controllers.painStoryController,
        );
      case 3:
        return WizardStep3MarketWidget(
          competitors: controllers.competitors,
          onAddCompetitor: onAddCompetitor,
          onDeleteCompetitor: onDeleteCompetitor,
          onChanged: onChanged,
        );
      case 4:
        return WizardStep4FinanceWidget(
          sellingPriceController: controllers.sellingPriceController,
          unitCostController: controllers.unitCostController,
          marketingBudgetController: controllers.marketingBudgetController,
        );
      case 5:
        return WizardStep5ValidationWidget(
          warrantyMonthsController: controllers.warrantyMonthsController,
          followersController: controllers.followersController,
        );
      case 6:
        return WizardStep6ReviewWidget(
          projectNameController: controllers.projectNameController,
          audienceDescriptionController: controllers.audienceDescriptionController,
          productNameController: controllers.productNameController,
          differentiatorController: controllers.differentiatorController,
          painStoryController: controllers.painStoryController,
          competitors: controllers.competitors,
          sellingPriceController: controllers.sellingPriceController,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
