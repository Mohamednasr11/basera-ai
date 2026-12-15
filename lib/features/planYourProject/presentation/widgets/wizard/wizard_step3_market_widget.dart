import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';
import '../../pages/project_wizard_page.dart';
import '../assistant_modal_widget.dart';

class WizardStep3MarketWidget extends StatelessWidget {
  final List<CompetitorEntry> competitors;
  final VoidCallback onAddCompetitor;
  final ValueChanged<int> onDeleteCompetitor;
  final VoidCallback onChanged;

  const WizardStep3MarketWidget({
    super.key,
    required this.competitors,
    required this.onAddCompetitor,
    required this.onDeleteCompetitor,
    required this.onChanged,
  });

  double get _calculatedAvgPrice {
    double total = 0;
    int count = 0;
    for (var c in competitors) {
      final p = double.tryParse(c.priceController.text.trim());
      if (p != null && p > 0) {
        total += p;
        count++;
      }
    }
    return count > 0 ? total / count : 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'خلينا نفهم السوق',
              style: AppTextStyles.heading1.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'مش مطلوب أرقام دقيقة. استخدم أقرب تقدير وبصيرة هيساعدك تحسنه.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'هل فيه طلب حالي على النوع ده؟',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.textPrimaryColor,
                  ),
                ),
                TextButton(
                  onPressed: () => AssistantModalWidget.show(
                    context,
                    title: 'إزاي تقدر قوة الطلب؟',
                    steps: [
                      'ابحث عن المنتج على 3 متاجر وقارن التقييمات والتعليقات.',
                      'راقب الأسئلة المتكررة في مجموعات فيسبوك وانستجرام.',
                      'اسأل 5 عملاء محتملين: هل اشتريت بديلاً خلال آخر سنة؟',
                    ],
                    resources: [
                      'المتاجر الإلكترونية',
                      'Google Trends',
                      'تطبيقات السوشيال',
                    ],
                    practicalExample: 'لو لقيت منتجات متعددة بتقييمات حديثة وأسئلة شراء متكررة، اختار «متوسطة» أو «قوية».',
                  ),
                  child: const Text(
                    'ساعدني أعرف 💡',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                _radioCard(
                  context,
                  'ضعيف',
                  'weak',
                  state.selectedDemandStrength,
                  cubit.selectDemandStrength,
                ),
                _radioCard(
                  context,
                  'متوسط',
                  'medium',
                  state.selectedDemandStrength,
                  cubit.selectDemandStrength,
                ),
                _radioCard(
                  context,
                  'قوي',
                  'strong',
                  state.selectedDemandStrength,
                  cubit.selectDemandStrength,
                ),
                _radioCard(
                  context,
                  'مش تأكد',
                  'unsure',
                  state.selectedDemandStrength,
                  cubit.selectDemandStrength,
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              'المنتجات والمنافسون المشابهون',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 10),
            ...List.generate(competitors.length, (index) {
              final comp = competitors[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.appBorderColor),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'منافس ${index + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: context.textPrimaryColor,
                          ),
                        ),
                        if (competitors.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 18,
                            ),
                            onPressed: () => onDeleteCompetitor(index),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            label: '',
                            hint: 'اسم المنتج أو المنافس',
                            controller: comp.nameController,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: AppTextField(
                            label: '',
                            hint: 'السعر ج.م',
                            controller: comp.priceController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => onChanged(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            OutlinedButton.icon(
              onPressed: onAddCompetitor,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('+ إضافة منافس'),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkCardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'متوسط سعر المنافسين',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        'بناءً على الأسعار المدخلة',
                        style: TextStyle(
                          color: AppColors.accentTeal,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_calculatedAvgPrice.toStringAsFixed(1)} ج.م',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _radioCard(
    BuildContext context,
    String title,
    String value,
    String groupValue,
    ValueChanged<String> onChanged,
  ) {
    final isSelected = value == groupValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (context.isDarkMode
                      ? const Color(0xFF1E3A8A)
                      : const Color(0xFFEFF6FF))
                : context.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : context.appBorderColor,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? AppColors.primary
                    : context.textPrimaryColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
