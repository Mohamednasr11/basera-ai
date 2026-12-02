import 'package:flutter/material.dart';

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

class WizardFormControllers {
  final projectNameController = TextEditingController(text: 'معداتك');
  final audienceDescriptionController = TextEditingController(text: 'كل ما هو له متعلق بمجال الجيم');
  final productNameController = TextEditingController(text: 'بروتين طبيعي');
  final productDescriptionController = TextEditingController(text: 'بروتين طبيعي جامد جدا فيه 100 جرام بروتين');
  final differentiatorController = TextEditingController(text: 'مستخلص من مواد طبيعية');
  final painStoryController = TextEditingController(text: 'السعر عالي التكلفة وغير متوفر في مصر وصعب الوصول');
  final List<CompetitorEntry> competitors = [CompetitorEntry()];
  final sellingPriceController = TextEditingController(text: '0');
  final unitCostController = TextEditingController(text: '0');
  final marketingBudgetController = TextEditingController(text: '0');
  final warrantyMonthsController = TextEditingController(text: '0');
  final followersController = TextEditingController(text: '0');

  void dispose() {
    projectNameController.dispose();
    audienceDescriptionController.dispose();
    productNameController.dispose();
    productDescriptionController.dispose();
    differentiatorController.dispose();
    painStoryController.dispose();
    for (var c in competitors) {
      c.dispose();
    }
    sellingPriceController.dispose();
    unitCostController.dispose();
    marketingBudgetController.dispose();
    warrantyMonthsController.dispose();
    followersController.dispose();
  }

  void submitStep({
    required int activeStep,
    required dynamic cubit,
    required dynamic state,
  }) {
    if (activeStep == 1) {
      cubit.submitStep(
        step: 1,
        stepProfile: {
          'project_name': projectNameController.text.trim(),
          'stage': state.selectedStage,
          'audience_segments': state.selectedAudienceSegments,
          'audience_description': audienceDescriptionController.text.trim(),
        },
      );
    } else if (activeStep == 2) {
      cubit.submitStep(
        step: 2,
        stepProfile: {
          'name': productNameController.text.trim(),
          'description': productDescriptionController.text.trim(),
          'differentiator': differentiatorController.text.trim(),
          'pain_points': state.selectedPainPoints,
          'pain_story': painStoryController.text.trim(),
        },
      );
    } else if (activeStep == 3) {
      final compsList = competitors.map((c) {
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
        final sell = double.tryParse(sellingPriceController.text.trim());
        final cost = double.tryParse(unitCostController.text.trim());
        final mkt = double.tryParse(marketingBudgetController.text.trim());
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
      final warranty = int.tryParse(warrantyMonthsController.text.trim()) ?? 0;
      final followers = int.tryParse(followersController.text.trim()) ?? 0;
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
}
