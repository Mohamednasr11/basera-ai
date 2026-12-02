import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';
import '../../pages/project_wizard_page.dart';

class WizardStep6ReviewWidget extends StatelessWidget {
  final TextEditingController projectNameController;
  final TextEditingController audienceDescriptionController;
  final TextEditingController productNameController;
  final TextEditingController differentiatorController;
  final TextEditingController painStoryController;
  final List<CompetitorEntry> competitors;
  final TextEditingController sellingPriceController;

  const WizardStep6ReviewWidget({
    super.key,
    required this.projectNameController,
    required this.audienceDescriptionController,
    required this.productNameController,
    required this.differentiatorController,
    required this.painStoryController,
    required this.competitors,
    required this.sellingPriceController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الخطوة الأخيرة: كل حاجة تمام؟', style: AppTextStyles.heading1.copyWith(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('راجع بيانات خطتك قبل ما بصيرة يبدأ التحليل.', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 20),

            _reviewCard('المشروع والجمهور', 1, cubit, [
              _reviewRow('اسم المشروع', projectNameController.text),
              _reviewRow('المجال', 'متجر لياقة بدنية'),
              _reviewRow('الجمهور', audienceDescriptionController.text),
            ]),
            const SizedBox(height: 14),

            _reviewCard('المنتج', 2, cubit, [
              _reviewRow('اسم المنتج', productNameController.text),
              _reviewRow('الميزة الأساسية', differentiatorController.text),
            ]),
            const SizedBox(height: 14),

            _reviewCard('السوق والماليات', 3, cubit, [
              _reviewRow('احتياج العميل', painStoryController.text),
              _reviewRow('قوة الطلب', state.selectedDemandStrength),
              _reviewRow('المنافسون المسجلون', '${competitors.length} منافسين'),
              _reviewRow('سعر البيع المتوقع', state.numbersUnknown ? 'غير معروف' : '${sellingPriceController.text} ج.م'),
            ]),
            const SizedBox(height: 14),

            _reviewCard('مصدر البيانات', 5, cubit, [
              _reviewRow('درجة ثقتك', state.selectedConfidence),
              _reviewRow('اختبار العملاء', state.selectedTestedWithCustomers),
            ]),
          ],
        );
      },
    );
  }

  Widget _reviewCard(String title, int stepTarget, WizardCubit cubit, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 15)),
              TextButton(onPressed: () => cubit.setStep(stepTarget), child: const Text('تعديل', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold))),
            ],
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary), textAlign: TextAlign.left)),
        ],
      ),
    );
  }
}
