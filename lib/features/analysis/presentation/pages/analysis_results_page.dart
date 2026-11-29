import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/pdf_downloader.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../../authentication/presentation/cubit/auth_state.dart';
import '../../../planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../cubit/analysis_cubit.dart';
import '../widgets/pdf_download_modal.dart';

class AnalysisResultsPage extends StatefulWidget {
  const AnalysisResultsPage({super.key});

  @override
  State<AnalysisResultsPage> createState() => _AnalysisResultsPageState();
}

class _AnalysisResultsPageState extends State<AnalysisResultsPage> {
  @override
  void initState() {
    super.initState();
    final projectId = context.read<PlanYourProjectCubit>().currentProjectId;
    if (projectId != null) {
      final currentAnalysisState = context.read<AnalysisCubit>().state;
      if (currentAnalysisState is! AnalysisLoadedState) {
        context.read<AnalysisCubit>().fetchReport(projectId);
      }
    }
  }

  void _triggerPdfDownload(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;
    final isLoggedIn = authState is AuthAuthenticatedState || FirebaseAuth.instance.currentUser != null;
    final projectId = context.read<PlanYourProjectCubit>().currentProjectId ?? 'demo';

    if (isLoggedIn) {
      ShowToast.showToastSuccessTop(
        message: 'جاري تنزيل التقرير بصيغة PDF...',
        context: context,
      );
      final success = await PdfDownloader.downloadAndOpenPdf(projectId: projectId);
      if (success && mounted) {
        ShowToast.showToastSuccessTop(
          message: 'تم تنزيل ملَف التقرير وفتحه بنجاح! 📄',
          context: context,
        );
      } else if (!success && mounted) {
        ShowToast.showToastErrorTop(
          message: 'توليد الـ PDF متاح على خادم Render الحي عند الرفع.',
          context: context,
        );
      }
    } else {
      PdfDownloadModal.show(
        context,
        onDownloadConfirmed: () async {
          ShowToast.showToastSuccessTop(
            message: 'جاري تنزيل التقرير بصيغة PDF...',
            context: context,
          );
          await PdfDownloader.downloadAndOpenPdf(projectId: projectId);
        },
      );
    }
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textPrimary),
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
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            final nextActions = (state is AnalysisLoadedState) ? state.report.verdict.nextActions : [];
            final nextActionText = nextActions.isNotEmpty
                ? nextActions.first.how
                : 'راجع الأرقام مع عملاء حقيقيين قبل ما تقرر.';

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dark Blue Hero Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.darkCardBackground,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkCardBackground.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Status Badge Tag
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF065F46),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, size: 12, color: AppColors.accentTeal),
                                SizedBox(width: 4),
                                Text(
                                  'اكتمل التحليل',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          Text(
                            'معداتك',
                            style: AppTextStyles.heading1.copyWith(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'متجر لياقة بدنية - خطة أولية',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 8),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '• جودة البيانات: متوسطة',
                              style: TextStyle(color: Color(0xFFFCD34D), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Inner Prediction Status Box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('قراءة الفرصة بناءً على مدخلاتك', style: TextStyle(color: Colors.white60, fontSize: 10)),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'واعدة مبدئياً',
                                        style: TextStyle(color: AppColors.accentTeal, fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'قراءة إيجابية وليست احتمال نجاح. قوة الاستنتاج مرتبطة بجودة بياناتك.',
                                        style: TextStyle(color: Colors.white70, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.track_changes_rounded, color: AppColors.accentTeal, size: 26),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Quick Download PDF Button Card
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _triggerPdfDownload(context),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.file_download_outlined, color: AppColors.primary, size: 20),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('تحميل PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      Text('يتطلب حساب', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Executive Summary Card ("الملخص التنفيذي")
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الملخص التنفيذي', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('فرصة واضحة في سوق نشط', style: AppTextStyles.heading2.copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                            'يستهدف مشروع معداتك شريحة كل ما هو له متعلق بمجال الجيم بحل يتميز بمستخلص من مواد طبيعية. البداية باختيار صغير ستساعدك تثبت الطلب قبل التوسع.',
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Prioritized Insights Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('أهم الـ Insights', style: AppTextStyles.heading2.copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                            const Text('مرتبة حسب الأولوية', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('عرض التفاصيل', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Card 1: Strong Opportunity
                    _buildInsightCard(
                      badgeText: 'فرصة قوية',
                      badgeColor: const Color(0xFFD1FAE5),
                      badgeTextColor: const Color(0xFF047857),
                      icon: Icons.track_changes_rounded,
                      iconColor: const Color(0xFF10B981),
                      title: 'ابتدأ بشريحة محددة',
                      subtitle: 'بالذات إسناد كل ما هو متعلق بمجال الجيم علشان تقلل تكلفة الوصول وتحسن رسالتك.',
                    ),
                    const SizedBox(height: 12),

                    // Card 2: Risk Action Required
                    _buildInsightCard(
                      badgeText: 'مخاطرة تحتاج متابعة',
                      badgeColor: const Color(0xFFFEF3C7),
                      badgeTextColor: const Color(0xFFB45309),
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xFFF59E0B),
                      title: 'اختبر حساسية السعر',
                      subtitle: nextActionText,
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

  Widget _buildInsightCard({
    required String badgeText,
    required Color badgeColor,
    required Color badgeTextColor,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(8)),
                  child: Text(badgeText, style: TextStyle(color: badgeTextColor, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.5), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ],
      ),
    );
  }
}
