import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/saved_projects_cubit.dart';

class SavedProjectsPage extends StatefulWidget {
  const SavedProjectsPage({super.key});

  @override
  State<SavedProjectsPage> createState() => _SavedProjectsPageState();
}

class _SavedProjectsPageState extends State<SavedProjectsPage> {
  int _selectedFilterIndex = 0; // 0: الكل, 1: مسودات, 2: مكتملة

  @override
  void initState() {
    super.initState();
    context.read<SavedProjectsCubit>().fetchSavedProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
              onPressed: () {},
            ),
          ],
          title: Column(
            children: [
              Text(
                'على هذا الجهاز',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'خططي',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        body: BlocConsumer<SavedProjectsCubit, SavedProjectsState>(
          listener: (context, state) {
            if (state is SavedProjectsErrorState) {
              ShowToast.showToastErrorTop(message: state.message, context: context);
            }
          },
          builder: (context, state) {
            final projects = (state is SavedProjectsLoadedState) ? state.projects : [];

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Informational Banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryLight),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: AppColors.primary, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مسوداتك المحلية',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'محفوظة على الجهاز الحالي فقط. اعمل حساب للمزامنة والحماية.',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Filter Chips Row
                    Row(
                      children: [
                        _buildFilterChip(0, 'الكل'),
                        const SizedBox(width: 8),
                        _buildFilterChip(1, 'مسودات'),
                        const SizedBox(width: 8),
                        _buildFilterChip(2, 'مكتملة'),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Saved Project Item List or Mock Card
                    if (state is SavedProjectsLoadingState)
                      const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    else if (projects.isEmpty)
                      _buildProjectCard(
                        id: 'demo-1',
                        name: 'معداتك',
                        field: 'متجر لياقة بدنية',
                        status: 'draft',
                        updatedText: 'تم التحديث اليوم',
                      )
                    else
                      ...projects.map((p) => _buildProjectCard(
                            id: p.id,
                            name: p.projectName,
                            field: 'متجر لياقة بدنية',
                            status: p.status,
                            updatedText: 'تم التحديث اليوم',
                          )),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilterIndex == index;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
      selected: isSelected,
      selectedColor: AppColors.darkCardBackground,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? AppColors.darkCardBackground : AppColors.border)),
      onSelected: (_) => setState(() => _selectedFilterIndex = index),
    );
  }

  Widget _buildProjectCard({
    required String id,
    required String name,
    required String field,
    required String status,
    required String updatedText,
  }) {
    final isAnalyzed = status == 'analyzed';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isAnalyzed ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isAnalyzed ? 'محللة' : 'مسودة محلية',
                  style: TextStyle(
                    color: isAnalyzed ? const Color(0xFF047857) : const Color(0xFFB45309),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                onPressed: () {
                  context.read<SavedProjectsCubit>().removeProject(id);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.description_outlined, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(field, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(updatedText, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              TextButton.icon(
                onPressed: () {
                  context.read<PlanYourProjectCubit>().currentProjectId = id;
                  if (isAnalyzed) {
                    Navigator.of(context).pushNamed(AppRouter.analysisResultsPage);
                  } else {
                    Navigator.of(context).pushNamed(AppRouter.campaignStep);
                  }
                },
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(isAnalyzed ? 'عرض التقرير' : 'استكمال الخطة', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
