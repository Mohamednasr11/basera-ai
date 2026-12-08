import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';

class WizardStep5ValidationWidget extends StatelessWidget {
  final TextEditingController warrantyMonthsController;
  final TextEditingController followersController;

  const WizardStep5ValidationWidget({
    super.key,
    required this.warrantyMonthsController,
    required this.followersController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التحقق والثقة', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 4),
            Text('قول لنا المعلومات دي مبنية على بحث ولا تقدير مبدئي.', style: AppTextStyles.bodyMedium.copyWith(color: context.textSecondaryColor)),
            const SizedBox(height: 20),

            Text('هل اختبرت الفكرة مع عملاء؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: state.selectedTestedWithCustomers,
              dropdownColor: context.cardColor,
              style: TextStyle(color: context.textPrimaryColor, fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                fillColor: context.cardColor,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: context.appBorderColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: context.appBorderColor)),
              ),
              items: const [
                DropdownMenuItem(value: 'not_yet', child: Text('لم اختبر الفكرة بعد')),
                DropdownMenuItem(value: 'interviews', child: Text('مقابلات واستبيانات')),
                DropdownMenuItem(value: 'pilot', child: Text('تجربة أولية / بايلوت')),
                DropdownMenuItem(value: 'sales', child: Text('مبيعات فعلية')),
              ],
              onChanged: (val) => cubit.selectTestedWithCustomers(val!),
            ),
            const SizedBox(height: 16),

            Text('هل البيع Online فقط؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: state.selectedOnlineOnly,
              dropdownColor: context.cardColor,
              style: TextStyle(color: context.textPrimaryColor, fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                fillColor: context.cardColor,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: context.appBorderColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: context.appBorderColor)),
              ),
              items: const [
                DropdownMenuItem(value: 'yes', child: Text('نعم')),
                DropdownMenuItem(value: 'no', child: Text('لا')),
                DropdownMenuItem(value: 'unsure', child: Text('غير متأكد')),
              ],
              onChanged: (val) => cubit.selectOnlineOnly(val!),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: AppTextField(label: 'مدة الضمان (اختياري)', hint: 'مثال: 12 شهر', controller: warrantyMonthsController, keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'عدد المتابعين', hint: 'مثال: 5000', controller: followersController, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 20),

            Text('مدى ثقتك في إجاباتك؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 10),
            _confidenceRadio(context, 'متأكد - عندي بحث أو أرقام فعلية', 'confident', state.selectedConfidence, cubit.selectConfidence),
            const SizedBox(height: 8),
            _confidenceRadio(context, 'تقدير قريب - قارنت أكثر من مصدر', 'close_estimate', state.selectedConfidence, cubit.selectConfidence),
            const SizedBox(height: 8),
            _confidenceRadio(context, 'مجرد تخمين - لسه محتاج أبحث وأتحقق', 'guess', state.selectedConfidence, cubit.selectConfidence),
          ],
        );
      },
    );
  }

  Widget _confidenceRadio(BuildContext context, String title, String value, String groupValue, ValueChanged<String> onChanged) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? (context.isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFEFF6FF))
              : context.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primary : context.appBorderColor),
        ),
        child: Row(children: [
          Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? AppColors.primary : context.textSecondaryColor, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: context.textPrimaryColor))),
        ]),
      ),
    );
  }
}
