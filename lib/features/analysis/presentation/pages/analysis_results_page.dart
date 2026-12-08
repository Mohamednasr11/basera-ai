import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/responsive_body.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/pdf_downloader.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/analysis_cubit.dart';
import '../widgets/results_executive_summary_widget.dart';
import '../widgets/results_hero_card_widget.dart';
import '../widgets/results_insight_card_widget.dart';
import '../widgets/results_quick_actions_widget.dart';

class AnalysisResultsPage extends StatefulWidget {
  const AnalysisResultsPage({super.key});

  @override
  State<AnalysisResultsPage> createState() => _AnalysisResultsPageState();
}

class _AnalysisResultsPageState extends State<AnalysisResultsPage> {
  Future<void> _handlePdfDownload(String? projectId) async {
    if (projectId == null) {
      ShowToast.showToastErrorTop(message: 'معرّف المشروع غير متوفر', context: context);
      return;
    }
    ShowToast.showToastSuccessTop(message: 'جاري تنزيل ملف الـ PDF...', context: context);
    final success = await PdfDownloader.downloadAndOpenPdf(projectId: projectId);
    if (!mounted) return;
    if (success) {
      ShowToast.showToastSuccessTop(message: 'تم تنزيل وفتح ملف الـ PDF بنجاح! 📄', context: context);
    } else {
      ShowToast.showToastErrorTop(message: 'تعذر تحميل ملف الـ PDF حالياً، يرجى المحاولة لاحقاً.', context: context);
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
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'نتيجة التقييم التقديري',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          centerTitle: true,
        ),
        body: BlocConsumer<AnalysisCubit, AnalysisState>(
          listener: (context, state) {
            if (state is AnalysisErrorState) {
              ShowToast.showToastErrorTop(message: state.message, context: context);
            }
          },
          builder: (context, state) {
            if (state is AnalysisLoadingState) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: CardSkeletonLoader(count: 3),
              );
            }

            final isLoaded = state is AnalysisLoadedState;
            final report = isLoaded ? state.report : null;
            final predictionText = report?.rawPrediction ?? 'Likely to Succeed';
            final modelScore = report?.modelScore;
            final disclaimer = report?.disclaimerAr;
            final isCountryWarning = report?.isCountryNotInTrainingData ?? false;
            final defaultsApplied = report?.defaultsApplied ?? const [];

            return SafeArea(
              child: ResponsiveBody(
                maxWidth: 840,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResultsHeroCardWidget(
                        predictionText: predictionText,
                        modelScore: modelScore,
                        disclaimer: disclaimer,
                        isCountryWarning: isCountryWarning,
                        defaultsApplied: defaultsApplied,
                      ),
                      const SizedBox(height: 16),

                      ResultsQuickActionsWidget(
                        onDownloadPdf: () => _handlePdfDownload(projectId),
                      ),
                      const SizedBox(height: 24),

                      const ResultsExecutiveSummaryWidget(),
                      const SizedBox(height: 28),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'أهم الـ Insights',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.heading2.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text('مرتبة حسب الأولوية', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 14),

                      const ResultsInsightCardWidget(
                        title: 'ابدأ بشريحة محدودة',
                        description: 'بالذات إسناد كل ما هو متعلق بمجال الجيم علشان تقلل تكلفة الوصول وتحسن رسالتك.',
                        badgeText: 'فرصة قوية',
                        badgeColor: Color(0xFF10B981),
                        icon: Icons.power_settings_new_rounded,
                      ),

                      const ResultsInsightCardWidget(
                        title: 'اختبر حساسية السعر',
                        description: 'راجع الأرقام مع عملاء حقيقيين قبل ما تقرر. المدة المتوقعة: 1-3 أيام.',
                        badgeText: 'مخاطرة تحتاج متابعة',
                        badgeColor: Color(0xFFF59E0B),
                        icon: Icons.shield_outlined,
                      ),
                      const SizedBox(height: 28),

                      // Bottom Action Buttons
                      AppButton(
                        text: 'العودة للرئيسية ',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRouter.dashboard,
                            (route) => false,
                          );
                        },
                      ),
                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: () {
                          if (projectId != null) {
                            context.read<PlanYourProjectCubit>().currentProjectId = projectId;
                          }
                          Navigator.of(context).pushNamed(AppRouter.campaignStep);
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.primary),
                        label: const Text(
                          'تعديل البيانات واختبار سيناريو جديد ',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          side: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 20),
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
