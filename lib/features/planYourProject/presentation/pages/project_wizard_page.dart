import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/plan_your_project_cubit.dart';
import '../widgets/assistant_modal_widget.dart';

class CompetitorEntry {
  TextEditingController nameController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController urlController = TextEditingController();
  TextEditingController notesController = TextEditingController();
}

class ProjectWizardPage extends StatefulWidget {
  const ProjectWizardPage({super.key});

  @override
  State<ProjectWizardPage> createState() => _ProjectWizardPageState();
}

class _ProjectWizardPageState extends State<ProjectWizardPage> {
  int _activeStep = 1; // Steps 1 to 5, and 6 for Review Summary

  // Step 1 Controllers
  final _projectNameController = TextEditingController(text: 'معداتك');
  String _selectedStage = 'in_development';
  final List<String> _selectedAudienceSegments = ['beginners', 'fitness_enthusiasts'];
  final _audienceDescriptionController = TextEditingController(text: 'كل ما هو له متعلق بمجال الجيم');

  // Step 2 Controllers
  final _productNameController = TextEditingController(text: 'بروتين طبيعي');
  final _productDescriptionController = TextEditingController(text: 'بروتين طبيعي جامد جدا فيه 100 جرام بروتين');
  final _differentiatorController = TextEditingController(text: 'مستخلص من مواد طبيعية');
  final List<String> _selectedPainPoints = ['high_price', 'takes_space'];
  final _painStoryController = TextEditingController(text: 'السعر عالي التكلفة وغير متوفر في مصر وصعب الوصول');

  // Step 3 Controllers
  String _selectedDemandStrength = 'strong';
  final List<CompetitorEntry> _competitors = [CompetitorEntry()];

  // Step 4 Controllers
  final _sellingPriceController = TextEditingController(text: '0');
  final _unitCostController = TextEditingController(text: '0');
  final _marketingBudgetController = TextEditingController(text: '0');
  bool _numbersUnknown = false;

  // Step 5 Controllers
  String _selectedTestedWithCustomers = 'not_yet';
  String _selectedOnlineOnly = 'unsure';
  final _warrantyMonthsController = TextEditingController(text: '0');
  final _followersController = TextEditingController(text: '0');
  String _selectedConfidence = 'guess';

  @override
  void dispose() {
    _projectNameController.dispose();
    _audienceDescriptionController.dispose();
    _productNameController.dispose();
    _productDescriptionController.dispose();
    _differentiatorController.dispose();
    _painStoryController.dispose();
    for (var c in _competitors) {
      c.nameController.dispose();
      c.priceController.dispose();
      c.urlController.dispose();
      c.notesController.dispose();
    }
    _sellingPriceController.dispose();
    _unitCostController.dispose();
    _marketingBudgetController.dispose();
    _warrantyMonthsController.dispose();
    _followersController.dispose();
    super.dispose();
  }

  void _submitCurrentStep() {
    final cubit = context.read<PlanYourProjectCubit>();

    if (_activeStep == 1) {
      cubit.submitStep(
        step: 1,
        stepProfile: {
          'project_name': _projectNameController.text.trim(),
          'stage': _selectedStage,
          'audience_segments': _selectedAudienceSegments,
          'audience_description': _audienceDescriptionController.text.trim(),
        },
      );
    } else if (_activeStep == 2) {
      cubit.submitStep(
        step: 2,
        stepProfile: {
          'name': _productNameController.text.trim(),
          'description': _productDescriptionController.text.trim(),
          'differentiator': _differentiatorController.text.trim(),
          'pain_points': _selectedPainPoints,
          'pain_story': _painStoryController.text.trim(),
        },
      );
    } else if (_activeStep == 3) {
      final compsList = _competitors.map((c) {
        final priceNum = double.tryParse(c.priceController.text.trim());
        return {
          'name': c.nameController.text.trim(),
          'price': ?priceNum,
          if (c.urlController.text.isNotEmpty) 'url': c.urlController.text.trim(),
          if (c.notesController.text.isNotEmpty) 'notes': c.notesController.text.trim(),
        };
      }).where((c) => (c['name'] as String).isNotEmpty).toList();

      cubit.submitStep(
        step: 3,
        stepProfile: {
          'demand_strength': _selectedDemandStrength,
          'competitors': compsList,
        },
      );
    } else if (_activeStep == 4) {
      if (_numbersUnknown) {
        cubit.submitStep(
          step: 4,
          stepProfile: {
            'selling_price': null,
            'unit_cost': null,
            'marketing_budget': null,
            'numbers_unknown': true,
            'currency': 'EGP',
          },
        );
      } else {
        final sell = double.tryParse(_sellingPriceController.text.trim());
        final cost = double.tryParse(_unitCostController.text.trim());
        final mkt = double.tryParse(_marketingBudgetController.text.trim());
        cubit.submitStep(
          step: 4,
          stepProfile: {
            'selling_price': sell,
            'unit_cost': cost,
            'marketing_budget': mkt,
            'numbers_unknown': false,
            'currency': 'EGP',
          },
        );
      }
    } else if (_activeStep == 5) {
      final warranty = int.tryParse(_warrantyMonthsController.text.trim()) ?? 0;
      final followers = int.tryParse(_followersController.text.trim()) ?? 0;
      cubit.submitStep(
        step: 5,
        stepProfile: {
          'tested_with_customers': _selectedTestedWithCustomers,
          'online_only': _selectedOnlineOnly,
          'warranty_months': warranty,
          'followers': followers,
          'confidence': _selectedConfidence,
        },
      );
    }
  }

  double get _calculatedAvgPrice {
    double total = 0;
    int count = 0;
    for (var c in _competitors) {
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textPrimary),
            onPressed: () {
              if (_activeStep > 1) {
                setState(() => _activeStep--);
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            _activeStep <= 5 ? 'الخطوة $_activeStep من 5' : 'الخطوة الأخيرة',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          centerTitle: true,
        ),
        body: BlocConsumer<PlanYourProjectCubit, PlanYourProjectState>(
          listener: (context, state) {
            if (state is PlanYourProjectStepState) {
              if (_activeStep < 5) {
                setState(() => _activeStep++);
              } else if (_activeStep == 5) {
                setState(() => _activeStep = 6); // Move to Plan Review Summary
              }
            } else if (state is PlanYourProjectErrorState) {
              ShowToast.showToastErrorTop(message: state.message, context: context);
            }
          },
          builder: (context, state) {
            final isLoading = state is PlanYourProjectLoadingState;
            return SafeArea(
              child: Column(
                children: [
                  // Step Indicator Bar
                  if (_activeStep <= 5)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (index) {
                          final stepNum = index + 1;
                          final isDone = stepNum < _activeStep;
                          final isCurrent = stepNum == _activeStep;
                          return Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isCurrent || isDone ? AppColors.primary : AppColors.background,
                              shape: BoxShape.circle,
                              border: Border.all(color: isCurrent || isDone ? AppColors.primary : AppColors.border),
                            ),
                            child: Center(
                              child: isDone
                                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                                  : Text(
                                      '$stepNum',
                                      style: TextStyle(
                                        color: isCurrent ? Colors.white : AppColors.textMuted,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                          );
                        }),
                      ),
                    ),

                  // Active Step Form Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: _buildActiveStepBody(context),
                    ),
                  ),

                  // Bottom Action Button
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: AppButton(
                      text: _activeStep == 5
                          ? 'مراجعة الخطة  ←'
                          : (_activeStep == 6 ? 'فحص جودة البيانات  ←' : 'حفظ والمتابعة  ←'),
                      isLoading: isLoading,
                      onPressed: () {
                        if (_activeStep <= 5) {
                          _submitCurrentStep();
                        } else {
                          Navigator.of(context).pushNamed(AppRouter.dataQualityPage);
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActiveStepBody(BuildContext context) {
    switch (_activeStep) {
      case 1:
        return _buildStep1Basics(context);
      case 2:
        return _buildStep2Product(context);
      case 3:
        return _buildStep3Market(context);
      case 4:
        return _buildStep4Finance(context);
      case 5:
        return _buildStep5Validation(context);
      case 6:
        return _buildStep6ReviewSummary(context);
      default:
        return Container();
    }
  }

  // --- Step 1: Basics ---
  Widget _buildStep1Basics(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('أساسيات المشروع', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('عرفنا على فكرتك والجمهور اللي بتستهدفه.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),

        AppTextField(label: 'اسم المشروع أو الاسم المبدئي', hint: 'مثال: FitFuel', controller: _projectNameController),
        const SizedBox(height: 16),

        Text('مجال المشروع', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: const Row(children: [Icon(Icons.storefront_outlined, size: 20, color: AppColors.textSecondary), SizedBox(width: 10), Text('متجر لياقة بدنية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))]),
        ),
        const SizedBox(height: 16),

        Text('مرحلة المشروع', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedStage,
          decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
          items: const [
            DropdownMenuItem(value: 'idea', child: Text('فكرة قيد الدراسة')),
            DropdownMenuItem(value: 'in_development', child: Text('منتج قيد التطوير')),
            DropdownMenuItem(value: 'prototype', child: Text('نموذج أولي جاهز')),
            DropdownMenuItem(value: 'launched', child: Text('إطلاق في السوق')),
          ],
          onChanged: (val) => setState(() => _selectedStage = val!),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('مين العملاء اللي هيشتري المنتج؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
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
            _chipItem('المبتدئين', 'beginners', _selectedAudienceSegments),
            _chipItem('المهتمين باللياقة', 'fitness_enthusiasts', _selectedAudienceSegments),
            _chipItem('الرياضيين المحترفين', 'pro_athletes', _selectedAudienceSegments),
            _chipItem('المدربين', 'trainers', _selectedAudienceSegments),
            _chipItem('أصحاب الأعمال', 'business_owners', _selectedAudienceSegments),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'أو اوصف جمهورك بطريقتك', hint: 'مثال: أصحاب جيمات صغيرة في القاهرة', controller: _audienceDescriptionController),
      ],
    );
  }

  // --- Step 2: Product ---
  Widget _buildStep2Product(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('تفاصيل المنتج', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('إيه اللي بتقدمه وإيه اللي بخليه مختلف؟', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),

        AppTextField(label: 'اسم المنتج أو الخدمة', hint: 'بروتين طبيعي', controller: _productNameController),
        const SizedBox(height: 16),
        AppTextField(label: 'وصف مختصر', hint: 'بروتين طبيعي جامد جدا فيه 100 جرام بروتين', controller: _productDescriptionController, maxLines: 3),
        const SizedBox(height: 16),
        AppTextField(label: 'إيه أهم ميزة مختلفة؟', hint: 'مستخلص من مواد طبيعية', controller: _differentiatorController),
        const SizedBox(height: 20),

        Text('إيه أصعب حاجة بيواجهها العميل؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chipItem('السعر مرتفع', 'high_price', _selectedPainPoints),
            _chipItem('المنتج بياخد مساحة كبيرة', 'takes_space', _selectedPainPoints),
            _chipItem('صعب الاستخدام', 'hard_to_use', _selectedPainPoints),
            _chipItem('الجودة ضعيفة', 'low_quality', _selectedPainPoints),
            _chipItem('مفيش ضمان كويس', 'no_warranty', _selectedPainPoints),
            _chipItem('مفيش منتج مناسب للمبتدئين', 'not_for_beginners', _selectedPainPoints),
            _chipItem('مشكلة أخرى', 'other', _selectedPainPoints),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'احكي لنا المشكلة بطريقتك', hint: 'السعر عالي التكلفة وغير متوفر في مصر وصعب الوصول', controller: _painStoryController, maxLines: 3),
      ],
    );
  }

  // --- Step 3: Market ---
  Widget _buildStep3Market(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('خلينا نفهم السوق', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('مش مطلوب أرقام دقيقة. استخدم أقرب تقدير وبصيرة هيساعدك تحسنه.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('هل فيه طلب حالي على النوع ده؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => AssistantModalWidget.show(
                context,
                title: 'إزاي تقدر قوة الطلب؟',
                steps: ['ابحث عن المنتج على 3 متاجر وقارن التقييمات والتعليقات.', 'راقب الأسئلة المتكررة في مجموعات فيسبوك وانستجرام.', 'اسأل 5 عملاء محتملين: هل اشتريت بديلاً خلال آخر سنة؟'],
                resources: ['المتاجر الإلكترونية', 'Google Trends', 'تطبيقات السوشيال'],
                practicalExample: 'لو لقيت منتجات متعددة بتقييمات حديثة وأسئلة شراء متكررة، اختار «متوسطة» أو «قوية».',
              ),
              child: const Text('ساعدني أعرف 💡', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        Row(
          children: [
            _radioCard('ضعيف', 'weak', _selectedDemandStrength, (val) => setState(() => _selectedDemandStrength = val)),
            _radioCard('متوسط', 'medium', _selectedDemandStrength, (val) => setState(() => _selectedDemandStrength = val)),
            _radioCard('قوي', 'strong', _selectedDemandStrength, (val) => setState(() => _selectedDemandStrength = val)),
            _radioCard('مش تأكد', 'unsure', _selectedDemandStrength, (val) => setState(() => _selectedDemandStrength = val)),
          ],
        ),
        const SizedBox(height: 20),

        Text('المنتجات والمنافسون المشابهون', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...List.generate(_competitors.length, (index) {
          final comp = _competitors[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('منافس ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    if (_competitors.length > 1)
                      IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18), onPressed: () => setState(() => _competitors.removeAt(index))),
                  ],
                ),
                Row(
                  children: [
                    Expanded(flex: 2, child: AppTextField(label: '', hint: 'اسم المنتج أو المنافس', controller: comp.nameController)),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: AppTextField(label: '', hint: 'السعر ج.م', controller: comp.priceController, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
                  ],
                ),
              ],
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: () => setState(() => _competitors.add(CompetitorEntry())),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('+ إضافة منافس'),
        ),
        const SizedBox(height: 16),

        // Live Calculated Average Competitor Price Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.darkCardBackground, borderRadius: BorderRadius.circular(16)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('متوسط سعر المنافسين', style: TextStyle(color: Colors.white70, fontSize: 12)), Text('بناءً على الأسعار المدخلة', style: TextStyle(color: AppColors.accentTeal, fontSize: 10))]),
              Text('${_calculatedAvgPrice.toStringAsFixed(1)} ج.م', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  // --- Step 4: Finance ---
  Widget _buildStep4Finance(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('التسعير والتكاليف', style: AppTextStyles.heading1.copyWith(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('أرقام تقريبية كفاية، وتقدر تسيب أي رقم مش معروف.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(child: AppTextField(label: 'سعر البيع المتوقع (ج.م)', hint: '0 ج.م', controller: _sellingPriceController, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: AppTextField(label: 'التكلفة للوحدة (ج.م)', hint: '0 ج.م', controller: _unitCostController, keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'ميزانية التسويق الشهرية (اختياري) (ج.م)', hint: '0 ج.م', controller: _marketingBudgetController, keyboardType: TextInputType.number),
        const SizedBox(height: 20),

        // Side Flow 1: "لا أعرف الأرقام دي بعد" Toggle Button
        GestureDetector(
          onTap: () {
            setState(() {
              _numbersUnknown = !_numbersUnknown;
              if (_numbersUnknown) {
                _sellingPriceController.text = '';
                _unitCostController.text = '';
                _marketingBudgetController.text = '';
              }
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _numbersUnknown ? AppColors.primaryLight : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _numbersUnknown ? AppColors.primary : AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_numbersUnknown ? Icons.check_circle : Icons.help_outline, color: _numbersUnknown ? AppColors.primary : AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Text(
                  'لا أعرف الأرقام دي بعد - هكمل بتقدير محدود',
                  style: TextStyle(color: _numbersUnknown ? AppColors.primary : AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Step 5: Validation ---
  Widget _buildStep5Validation(BuildContext context) {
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
          initialValue: _selectedTestedWithCustomers,
          decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
          items: const [
            DropdownMenuItem(value: 'not_yet', child: Text('لم اختبر الفكرة بعد')),
            DropdownMenuItem(value: 'interviews', child: Text('مقابلات واستبيانات')),
            DropdownMenuItem(value: 'pilot', child: Text('تجربة أولية / بايلوت')),
            DropdownMenuItem(value: 'sales', child: Text('مبيعات فعلية')),
          ],
          onChanged: (val) => setState(() => _selectedTestedWithCustomers = val!),
        ),
        const SizedBox(height: 16),

        Text('هل البيع Online فقط؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedOnlineOnly,
          decoration: InputDecoration(fillColor: Colors.white, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border))),
          items: const [
            DropdownMenuItem(value: 'yes', child: Text('نعم')),
            DropdownMenuItem(value: 'no', child: Text('لا')),
            DropdownMenuItem(value: 'unsure', child: Text('غير متأكد')),
          ],
          onChanged: (val) => setState(() => _selectedOnlineOnly = val!),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(child: AppTextField(label: 'مدة الضمان (اختياري)', hint: '0 شهر', controller: _warrantyMonthsController, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: AppTextField(label: 'عدد المتابعين', hint: '0', controller: _followersController, keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 20),

        Text('مدى ثقتك في إجاباتك؟', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _confidenceRadio('متأكد - عندي بحث أو أرقام فعلية', 'confident', _selectedConfidence, (val) => setState(() => _selectedConfidence = val)),
        const SizedBox(height: 8),
        _confidenceRadio('تقدير قريب - قارنت أكثر من مصدر', 'close_estimate', _selectedConfidence, (val) => setState(() => _selectedConfidence = val)),
        const SizedBox(height: 8),
        _confidenceRadio('مجرد تخمين - لسه محتاج أبحث وأتحقق', 'guess', _selectedConfidence, (val) => setState(() => _selectedConfidence = val)),
      ],
    );
  }

  // --- Step 6: Plan Review Summary ("كل حاجة تمام؟") ---
  Widget _buildStep6ReviewSummary(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الخطوة الأخيرة: كل حاجة تمام؟', style: AppTextStyles.heading1.copyWith(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('راجع بيانات خطتك قبل ما بصيرة يبدأ التحليل.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),

        _reviewCard('المشروع والجمهور', 1, [
          _reviewRow('اسم المشروع', _projectNameController.text),
          _reviewRow('المجال', 'متجر لياقة بدنية'),
          _reviewRow('الجمهور', _audienceDescriptionController.text),
        ]),
        const SizedBox(height: 14),

        _reviewCard('المنتج', 2, [
          _reviewRow('اسم المنتج', _productNameController.text),
          _reviewRow('الميزة الأساسية', _differentiatorController.text),
        ]),
        const SizedBox(height: 14),

        _reviewCard('السوق والماليات', 3, [
          _reviewRow('احتياج العميل', _painStoryController.text),
          _reviewRow('قوة الطلب', _selectedDemandStrength),
          _reviewRow('المنافسون المسجلون', '${_competitors.length} منافسين'),
          _reviewRow('سعر البيع المتوقع', _numbersUnknown ? 'غير معروف' : '${_sellingPriceController.text} ج.م'),
        ]),
        const SizedBox(height: 14),

        _reviewCard('مصدر البيانات', 5, [
          _reviewRow('درجة ثقتك', _selectedConfidence),
          _reviewRow('اختبار العملاء', _selectedTestedWithCustomers),
        ]),
      ],
    );
  }

  // Helper Widgets
  Widget _chipItem(String title, String key, List<String> list) {
    final isSelected = list.contains(key);
    return ChoiceChip(
      label: Text(title, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            list.add(key);
          } else {
            list.remove(key);
          }
        });
      },
    );
  }

  Widget _radioCard(String title, String value, String groupValue, ValueChanged<String> onChanged) {
    final isSelected = value == groupValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: isSelected ? const Color(0xFFEFF6FF) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? AppColors.primary : AppColors.border)),
          child: Center(child: Text(title, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? AppColors.primary : AppColors.textPrimary))),
        ),
      ),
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

  Widget _reviewCard(String title, int stepTarget, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, fontSize: 15)),
              TextButton(onPressed: () => setState(() => _activeStep = stepTarget), child: const Text('تعديل', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold))),
            ],
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary), textAlign: TextAlign.left)),
        ],
      ),
    );
  }
}
