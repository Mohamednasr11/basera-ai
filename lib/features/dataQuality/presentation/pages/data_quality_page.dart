import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../analysis/presentation/cubit/analysis_cubit.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/data_quality_cubit.dart';

class DataQualityPage extends StatefulWidget {
  const DataQualityPage({super.key});

  @override
  State<DataQualityPage> createState() => _DataQualityPageState();
}

class _DataQualityPageState extends State<DataQualityPage> {
  @override
  void initState() {
    super.initState();
    final projectId = context.read<PlanYourProjectCubit>().currentProjectId;
    if (projectId != null) {
      context.read<DataQualityCubit>().fetchProjectDataQuality(projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectId = context.read<PlanYourProjectCubit>().currentProjectId;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'فحص جودة البيانات',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          centerTitle: true,
        ),
        body: BlocConsumer<DataQualityCubit, DataQualityState>(
          listener: (context, state) {
            if (state is DataQualityErrorState) {
              ShowToast.showToastErrorTop(message: state.message, context: context);
            }
          },
          builder: (context, state) {
            if (state is DataQualityLoadingState) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            final score = (state is DataQualityLoadedState) ? state.quality.score : 55;
            final sections = (state is DataQualityLoadedState)
                ? state.quality.sections
                : {'product': 100, 'pricing': 40, 'market_research': 36, 'validation': 20};

            final suggestions = (state is DataQualityLoadedState) ? state.quality.suggestions : [];
            final firstSuggestionMsg = suggestions.isNotEmpty
                ? suggestions.first.messageAr
                : 'إضافة 3 أسعار منافسين على الأقل هتخلي توصيات التسعير أكثر فائدة.';

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    // Dynamic Circular Score Ring
                    Center(
                      child: SizedBox(
                        width: 140,
                        height: 140,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 130,
                              height: 130,
                              child: CircularProgressIndicator(
                                value: score / 100,
                                strokeWidth: 12,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$score%',
                                  style: AppTextStyles.heading1.copyWith(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'درجة البيانات',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text('خطتك جاهزة للتحليل', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('نقدر نبدأ، ونحسنها بعدين', style: AppTextStyles.heading1.copyWith(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      'النتيجة هتعكس جودة المعلومات اللي قدمتها، ومش هنعرض التقديرات كأنها حقائق مؤكدة.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),

                    // 4 Section Progress Bars
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                      child: Column(
                        children: [
                          _buildSectionBar('بيانات المنتج', sections['product'] ?? 100, const Color(0xFF10B981)),
                          const SizedBox(height: 14),
                          _buildSectionBar('التسعير والتكلفة', sections['pricing'] ?? 40, AppColors.primary),
                          const SizedBox(height: 14),
                          _buildSectionBar('بحث السوق', sections['market_research'] ?? 36, const Color(0xFFF59E0B)),
                          const SizedBox(height: 14),
                          _buildSectionBar('التحقق من العملاء', sections['validation'] ?? 20, const Color(0xFFF59E0B)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Improvement Opportunity Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFD97706), size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('فرصة للتحسين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF92400E))),
                                const SizedBox(height: 2),
                                Text(firstSuggestionMsg, style: const TextStyle(fontSize: 11, color: Color(0xFFB45309))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Action 1: Improve Data First
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('تحسين البيانات أولاً', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(height: 14),

                    // Action 2: Proceed with Analysis (Triggers POST /analyze)
                    BlocConsumer<AnalysisCubit, AnalysisState>(
                      listener: (context, analysisState) {
                        if (analysisState is AnalysisLoadedState) {
                          ShowToast.showToastSuccessTop(message: 'تم تحليل المشروع بنجاح!', context: context);
                          Navigator.of(context).pushReplacementNamed(AppRouter.analysisResultsPage);
                        } else if (analysisState is AnalysisErrorState) {
                          ShowToast.showToastErrorTop(message: analysisState.message, context: context);
                        }
                      },
                      builder: (context, analysisState) {
                        return AppButton(
                          text: 'متابعة التحليل ✨',
                          isLoading: analysisState is AnalysisLoadingState,
                          onPressed: () {
                            if (projectId != null) {
                              context.read<AnalysisCubit>().runAnalysis(projectId);
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionBar(String title, int percent, Color barColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
            Text('$percent%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 6,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
