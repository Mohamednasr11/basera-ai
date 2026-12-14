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
            Text(
              'الخطوة الأخيرة: كل حاجة تمام؟',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'راجع بيانات خطتك قبل ما بصيرة يبدأ التحليل.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 20),

            _reviewCard(context, 'المشروع والجمهور', 1, cubit, [
              _reviewRow(context, 'اسم المشروع', projectNameController.text),
              _reviewRow(context, 'المجال', 'متجر لياقة بدنية'),
              _reviewRow(
                context,
                'الجمهور',
                audienceDescriptionController.text,
              ),
            ]),
            const SizedBox(height: 14),

            _reviewCard(context, 'المنتج', 2, cubit, [
              _reviewRow(context, 'اسم المنتج', productNameController.text),
              _reviewRow(
                context,
                'الميزة الأساسية',
                differentiatorController.text,
              ),
            ]),
            const SizedBox(height: 14),

            _reviewCard(context, 'السوق والماليات', 3, cubit, [
              _reviewRow(context, 'احتياج العميل', painStoryController.text),
              _reviewRow(context, 'قوة الطلب', state.selectedDemandStrength),
              _reviewRow(
                context,
                'المنافسون المسجلون',
                '${competitors.length} منافسين',
              ),
              _reviewRow(
                context,
                'سعر البيع المتوقع',
                state.numbersUnknown
                    ? 'غير معروف'
                    : '${sellingPriceController.text} ج.م',
              ),
            ]),
            const SizedBox(height: 14),

            _reviewCard(context, 'مصدر البيانات', 5, cubit, [
              _reviewRow(context, 'درجة ثقتك', state.selectedConfidence),
              _reviewRow(
                context,
                'اختبار العملاء',
                state.selectedTestedWithCustomers,
              ),
            ]),
          ],
        );
      },
    );
  }

  Widget _reviewCard(
    BuildContext context,
    String title,
    int stepTarget,
    WizardCubit cubit,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: context.textPrimaryColor,
                ),
              ),
              TextButton(
                onPressed: () => cubit.setStep(stepTarget),
                child: Text(
                  'تعديل',
                  style: TextStyle(
                    color: context.textSecondaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Divider(color: context.appBorderColor),
          ...children,
        ],
      ),
    );
  }

  Widget _reviewRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: context.textPrimaryColor,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
