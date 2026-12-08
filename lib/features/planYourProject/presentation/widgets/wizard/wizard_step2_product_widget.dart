import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';

class WizardStep2ProductWidget extends StatelessWidget {
  final TextEditingController productNameController;
  final TextEditingController productDescriptionController;
  final TextEditingController differentiatorController;
  final TextEditingController painStoryController;

  const WizardStep2ProductWidget({
    super.key,
    required this.productNameController,
    required this.productDescriptionController,
    required this.differentiatorController,
    required this.painStoryController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تفاصيل المنتج', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 4),
            Text('إيه اللي بتقدمه وإيه اللي بخليه مختلف؟', style: AppTextStyles.bodyMedium.copyWith(color: context.textSecondaryColor)),
            const SizedBox(height: 20),

            AppTextField(label: 'اسم المنتج أو الخدمة', hint: 'مثال: بروتين طبيعي', controller: productNameController),
            const SizedBox(height: 16),
            AppTextField(label: 'وصف مختصر', hint: 'مثال: مكمل بروتين مستخلص من مكونات نباتية طبيعية', controller: productDescriptionController, maxLines: 3),
            const SizedBox(height: 16),
            AppTextField(label: 'إيه أهم ميزة مختلفة؟', hint: 'مثال: خالٍ من المواد الحافظة وسريع الامتصاص', controller: differentiatorController),
            const SizedBox(height: 20),

            Text('إيه أصعب حاجة بيواجهها العميل؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chipItem(context, 'السعر مرتفع', 'high_price', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'المنتج بياخد مساحة كبيرة', 'takes_space', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'صعب الاستخدام', 'hard_to_use', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'الجودة ضعيفة', 'low_quality', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'مفيش ضمان كويس', 'no_warranty', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'مفيش منتج مناسب للمبتدئين', 'not_for_beginners', state.selectedPainPoints, cubit.togglePainPoint),
                _chipItem(context, 'مشكلة أخرى', 'other', state.selectedPainPoints, cubit.togglePainPoint),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(label: 'احكي لنا المشكلة بطريقتك', hint: 'مثال: الأسعار المرتفعة وعدم توفر منتج محلي عالي الجودة', controller: painStoryController, maxLines: 3),
          ],
        );
      },
    );
  }

  Widget _chipItem(BuildContext context, String title, String key, List<String> list, ValueChanged<String> onToggle) {
    final isSelected = list.contains(key);
    return ChoiceChip(
      label: Text(title, style: TextStyle(color: isSelected ? Colors.white : context.textPrimaryColor, fontSize: 12, fontWeight: FontWeight.w600)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: context.cardColor,
      side: BorderSide(color: isSelected ? AppColors.primary : context.appBorderColor),
      onSelected: (_) => onToggle(key),
    );
  }
}
