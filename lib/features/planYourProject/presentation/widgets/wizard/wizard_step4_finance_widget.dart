import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';

class WizardStep4FinanceWidget extends StatelessWidget {
  final TextEditingController sellingPriceController;
  final TextEditingController unitCostController;
  final TextEditingController marketingBudgetController;

  const WizardStep4FinanceWidget({
    super.key,
    required this.sellingPriceController,
    required this.unitCostController,
    required this.marketingBudgetController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التسعير والتكاليف', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 4),
            Text('أرقام تقريبية كفاية، وتقدر تسيب أي رقم مش معروف.', style: AppTextStyles.bodyMedium.copyWith(color: context.textSecondaryColor)),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: AppTextField(label: 'سعر البيع المتوقع (ج.م)', hint: '0 ج.م', controller: sellingPriceController, keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'التكلفة للوحدة (ج.م)', hint: '0 ج.م', controller: unitCostController, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(label: 'ميزانية التسويق الشهرية (اختياري) (ج.م)', hint: '0 ج.م', controller: marketingBudgetController, keyboardType: TextInputType.number),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: () {
                cubit.toggleNumbersUnknown();
                if (!state.numbersUnknown) {
                  sellingPriceController.text = '';
                  unitCostController.text = '';
                  marketingBudgetController.text = '';
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: state.numbersUnknown
                      ? (context.isDarkMode ? const Color(0xFF1E3A8A) : AppColors.primaryLight)
                      : context.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: state.numbersUnknown ? AppColors.primary : context.appBorderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(state.numbersUnknown ? Icons.check_circle : Icons.help_outline, color: state.numbersUnknown ? AppColors.primary : context.textSecondaryColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'لا أعرف الأرقام دي بعد - هكمل بتقدير محدود',
                      style: TextStyle(color: state.numbersUnknown ? AppColors.primary : context.textPrimaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
