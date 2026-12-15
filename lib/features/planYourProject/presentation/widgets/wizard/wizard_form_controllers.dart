import 'package:flutter/material.dart';
import 'package:bassera_ai/core/utils/toast/toast.dart';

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
  final projectNameController = TextEditingController();
  final audienceDescriptionController = TextEditingController();
  final productNameController = TextEditingController();
  final productDescriptionController = TextEditingController();
  final differentiatorController = TextEditingController();
  final painStoryController = TextEditingController();
  final List<CompetitorEntry> competitors = [CompetitorEntry()];
  final sellingPriceController = TextEditingController();
  final unitCostController = TextEditingController();
  final marketingBudgetController = TextEditingController();
  final warrantyMonthsController = TextEditingController();
  final followersController = TextEditingController();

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
    BuildContext? context,
  }) {
    if (activeStep == 1) {
      final name = projectNameController.text.trim();
      if (name.isEmpty) {
        if (context != null) {
          ShowToast.showToastErrorTop(
            message: 'اسم المشروع مطلوب (This field is required)',
            context: context,
          );
        }
        return;
      }
      cubit.submitStep(
        step: 1,
        stepProfile: {
          'project_name': name,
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
        final sellText = sellingPriceController.text.trim();
        double? sell;
        if (sellText.isNotEmpty) {
          sell = double.tryParse(sellText);
          if (sell == null || sell <= 0) {
            if (context != null) {
              ShowToast.showToastErrorTop(
                message: 'أدخل سعر موجب صالح (Enter a valid positive price)',
                context: context,
              );
            }
            return;
          }
        }

        final costText = unitCostController.text.trim();
        double? cost;
        if (costText.isNotEmpty) {
          cost = double.tryParse(costText);
          if (cost == null || cost < 0) {
            if (context != null) {
              ShowToast.showToastErrorTop(
                message: 'يرجى إدخال تكلفة رقمية موجبة صالحة (Please enter a valid number)',
                context: context,
              );
            }
            return;
          }
        }

        final mktText = marketingBudgetController.text.trim();
        final mkt = double.tryParse(mktText);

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
