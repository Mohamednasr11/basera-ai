import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/field_catalog_helper.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../saved_projects/presentation/cubit/saved_projects_cubit.dart';
import '../../cubit/wizard_cubit.dart';
import '../../cubit/wizard_state.dart';
import '../assistant_modal_widget.dart';

class WizardStep1BasicsWidget extends StatelessWidget {
  final TextEditingController projectNameController;
  final TextEditingController audienceDescriptionController;

  const WizardStep1BasicsWidget({
    super.key,
    required this.projectNameController,
    required this.audienceDescriptionController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();

        String fieldTitle = 'فكرة مشروع جديدة';
        try {
          final savedProjectsState = context.watch<SavedProjectsCubit>().state;
          if (savedProjectsState is SavedProjectsLoadedState && savedProjectsState.projects.isNotEmpty) {
            fieldTitle = FieldCatalogHelper.getFieldTitle(savedProjectsState.projects.first.fieldId);
          }
        } catch (_) {}

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('أساسيات المشروع', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('عرفنا على فكرتك والجمهور اللي بتستهدفه.', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 20),

            AppTextField(label: 'اسم المشروع أو الاسم المبدئي', hint: 'مثال: FitFuel', controller: projectNameController),
            const SizedBox(height: 16),

            Text('مجال المشروع', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      fieldTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text('مرحلة المشروع', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: state.selectedStage,
              isExpanded: true,
              decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
              items: const [
                DropdownMenuItem(value: 'idea', child: Text('فكرة قيد الدراسة', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'in_development', child: Text('منتج قيد التطوير', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'prototype', child: Text('نموذج أولي جاهز', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'launched', child: Text('إطلاق في السوق', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (val) => cubit.selectStage(val!),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'مين العملاء اللي هيشتري المنتج؟',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => AssistantModalWidget.show(
                    context,
                    title: 'إزاي تحدد عميلك الأساسي؟',
                    steps: ['فكر مين بيستخدم المنتج ومين بيدفع تمنه.', 'اختار شريحة واحدة الأول بدل ما تستهدف الجميع.', 'اتكلم مع 5 أشخاص من الشريحة واسألهم عن عادات الشراء.'],
                    resources: ['عملاء محتملون', 'مجموعات الرياضة', 'المدربين وأصحاب الجيمات'],
                    practicalExample: 'بدل «كل المهتمين بالرياضة»، اكتب «أصحاب الشقق السكنية اللي بيتمرنوا في البيت».',
                  ),
                  child: const Text('ساعدني أعرف 💡', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chipItem('المبتدئين', 'beginners', state.selectedAudienceSegments, cubit.toggleAudienceSegment),
                _chipItem('المهتمين باللياقة', 'fitness_enthusiasts', state.selectedAudienceSegments, cubit.toggleAudienceSegment),
                _chipItem('الرياضيين المحترفين', 'pro_athletes', state.selectedAudienceSegments, cubit.toggleAudienceSegment),
                _chipItem('المدربين', 'trainers', state.selectedAudienceSegments, cubit.toggleAudienceSegment),
                _chipItem('أصحاب الأعمال', 'business_owners', state.selectedAudienceSegments, cubit.toggleAudienceSegment),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(label: 'أو اوصف جمهورك بطريقتك', hint: 'مثال: أصحاب جيمات صغيرة في القاهرة', controller: audienceDescriptionController),
          ],
        );
      },
    );
  }

  Widget _chipItem(String title, String key, List<String> list, ValueChanged<String> onToggle) {
    final isSelected = list.contains(key);
    return ChoiceChip(
      label: Text(title, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      onSelected: (_) => onToggle(key),
    );
  }
}
