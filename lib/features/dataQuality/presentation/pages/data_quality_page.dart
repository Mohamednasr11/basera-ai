import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../analysis/presentation/cubit/analysis_cubit.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/data_quality_cubit.dart';
import '../widgets/data_quality_opportunity_card_widget.dart';
import '../widgets/data_quality_score_ring_widget.dart';
import '../widgets/data_quality_sections_list_widget.dart';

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
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_forward_ios_rounded, size: 18, color: context.textPrimaryColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'فحص جودة البيانات',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: context.textPrimaryColor),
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
              return const Padding(
                padding: EdgeInsets.all(24),
                child: CardSkeletonLoader(count: 3),
              );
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
              child: ResponsiveBody(
                maxWidth: 720,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    children: [
                      DataQualityScoreRingWidget(score: score),
                      const SizedBox(height: 20),

                      Text('خطتك جاهزة للتحليل', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('نقدر نبدأ، ونحسنها بعدين', style: AppTextStyles.heading1.copyWith(fontSize: 22, fontWeight: FontWeight.bold, color: context.textPrimaryColor)),
                      const SizedBox(height: 6),
                      Text(
                        'النتيجة هتعكس جودة المعلومات اللي قدمتها، ومش هنعرض التقديرات كأنها حقائق مؤكدة.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: 12, color: context.textSecondaryColor),
                      ),
                      const SizedBox(height: 24),

                      DataQualitySectionsListWidget(sections: sections),
                      const SizedBox(height: 20),

                      DataQualityOpportunityCardWidget(message: firstSuggestionMsg),
                      const SizedBox(height: 20),

                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('تحسين البيانات أولاً', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                      const SizedBox(height: 14),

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
              ),
            );
          },
        ),
      ),
    );
  }
}
