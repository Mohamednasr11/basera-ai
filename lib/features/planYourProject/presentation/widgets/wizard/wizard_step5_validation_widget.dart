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
            Text('التحقق والثقة', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('قول لنا المعلومات دي مبنية على بحث ولا تقدير مبدئي.', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 20),

            Text('هل اختبرت الفكرة مع عملاء؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: state.selectedTestedWithCustomers,
              decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
              items: const [
                DropdownMenuItem(value: 'not_yet', child: Text('لم اختبر الفكرة بعد')),
                DropdownMenuItem(value: 'interviews', child: Text('مقابلات واستبيانات')),
                DropdownMenuItem(value: 'pilot', child: Text('تجربة أولية / بايلوت')),
                DropdownMenuItem(value: 'sales', child: Text('مبيعات فعلية')),
              ],
              onChanged: (val) => cubit.selectTestedWithCustomers(val!),
            ),
            const SizedBox(height: 16),

            Text('هل البيع Online فقط؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: state.selectedOnlineOnly,
              decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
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

            Text('مدى ثقتك في إجاباتك؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _confidenceRadio('متأكد - عندي بحث أو أرقام فعلية', 'confident', state.selectedConfidence, cubit.selectConfidence),
            const SizedBox(height: 8),
            _confidenceRadio('تقدير قريب - قارنت أكثر من مصدر', 'close_estimate', state.selectedConfidence, cubit.selectConfidence),
            const SizedBox(height: 8),
            _confidenceRadio('مجرد تخمين - لسه محتاج أبحث وأتحقق', 'guess', state.selectedConfidence, cubit.selectConfidence),
          ],
        );
      },
    );
  }

  Widget _confidenceRadio(String title, String value, String groupValue, ValueChanged<String> onChanged) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: isSelected ? const Color(0xFFEFF6FF) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: isSelected ? AppColors.primary : AppColors.border)),
        child: Row(children: [Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? AppColors.primary : AppColors.textMuted, size: 18), const SizedBox(width: 10), Text(title, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: AppColors.textPrimary))]),
      ),
    );
  }
}
