import 'package:flutter_test/flutter_test.dart';
import 'package:bassera_ai/features/analysis/data/models/analysis_report_model.dart';
import 'package:bassera_ai/features/meta/data/models/field_catalog_model.dart';

void main() {
  group('ML Backend v2.0.0 Fixed Contract Tests', () {
    final fixedCases = [
      {
        'main_category': 'Technology',
        'country': 'US',
        'month': 6,
        'goal_usd': 10000,
        'duration': 30,
        'prediction': 'Unlikely to Succeed',
        'model_score': 0.432228,
      },
      {
        'main_category': 'Design',
        'country': 'GB',
        'month': 3,
        'goal_usd': 5000,
        'duration': 45,
        'prediction': 'Likely to Succeed',
        'model_score': 0.576631,
      },
      {
        'main_category': 'Food',
        'country': 'FR',
        'month': 12,
        'goal_usd': 25000,
        'duration': 60,
        'prediction': 'Unlikely to Succeed',
        'model_score': 0.259811,
      },
      {
        'main_category': 'Games',
        'country': 'JP',
        'month': 7,
        'goal_usd': 7500,
        'duration': 20,
        'prediction': 'Likely to Succeed',
        'model_score': 0.531992,
      },
      {
        'main_category': 'Crafts',
        'country': 'MX',
        'month': 9,
        'goal_usd': 1500,
        'duration': 15,
        'prediction': 'Unlikely to Succeed',
        'model_score': 0.325368,
      },
      {
        'main_category': 'Publishing',
        'country': 'US',
        'month': 1,
        'goal_usd': 30000,
        'duration': 100,
        'prediction': 'Unlikely to Succeed',
        'model_score': 0.181384,
      },
    ];

    for (var i = 0; i < fixedCases.length; i++) {
      final caseData = fixedCases[i];
      test('Fixed Case #${i + 1}: ${caseData['main_category']} - ${caseData['prediction']}', () {
        final mockJsonResponse = {
          'success': true,
          'data': {
            'analysis_id': 'fixed-test-${i + 1}',
            'generated_at': '2026-12-08T20:00:00.000Z',
            'model_version': '2.0.0',
            'prediction': {
              'prediction': caseData['prediction'],
              'model_score': caseData['model_score'],
              'score_type': 'uncalibrated_score',
              'goal_used_usd': caseData['goal_usd'],
              'model_version': '2.0.0',
              'warnings': caseData['country'] == 'EG' ? ['country_not_in_training_data'] : [],
              'defaults_applied': [],
              'assumptions': {
                'goal_assumed': false,
                'goal_usd': caseData['goal_usd'],
                'country': caseData['country'],
                'duration_days': caseData['duration'],
                'launch_month': caseData['month'],
              },
              'disclaimer': {
                'ar': 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.',
                'en': 'The model score is uncalibrated and is not a guaranteed success percentage.',
              },
              'model_finding': {
                'prediction': caseData['prediction'],
                'model_score': caseData['model_score'],
                'score_type': 'uncalibrated_score',
                'decision_path': [],
                'feature_importance': {
                  'main_category': 0.2,
                  'country': 0.1,
                  'launch_month': 0.15,
                  'log_goal_usd': 0.35,
                  'duration_days': 0.2,
                },
                'final_leaf_prediction': {
                  'leaf_node_id': 0,
                  'failed': 1.0 - (caseData['model_score'] as double),
                  'successful': caseData['model_score'],
                },
              },
            },
          },
        };

        final model = AnalysisReportModel.fromJson(mockJsonResponse);

        expect(model.modelVersion, equals('2.0.0'));
        expect(model.rawPrediction, equals(caseData['prediction']));
        expect(model.modelScore, equals(caseData['model_score']));
        expect(model.scoreType, equals('uncalibrated_score'));
        expect(model.disclaimerAr, contains('غير معايرة'));

        if (caseData['prediction'] == 'Likely to Succeed') {
          expect(model.localizedPrediction, equals('مؤشر النموذج: احتمال مرجعي للنجاح'));
        } else {
          expect(model.localizedPrediction, equals('مؤشر النموذج: احتمال مرجعي للفشل'));
        }
      });
    }

    test('Meta endpoint model contract parsing for logistic_regression v2.0.0', () {
      final metaJson = {
        'success': true,
        'data': {
          'fields': [],
          'model': {
            'name': 'logistic_regression',
            'version': '2.0.0',
            'metrics': {'accuracy': 0.65},
          },
          'limitations': ['The score is uncalibrated.'],
          'disclaimer': {
            'ar': 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.',
            'en': 'The model score is uncalibrated and is not a guaranteed success percentage.',
          },
        },
      };

      final catalog = FieldCatalogModel.fromJson(metaJson);

      expect(catalog.modelName, equals('logistic_regression'));
      expect(catalog.modelVersion, equals('2.0.0'));
      expect(catalog.limitations, contains('The score is uncalibrated.'));
      expect(catalog.disclaimer['ar'], contains('غير معايرة'));
    });

    test('Fallback behavior when model_finding is absent', () {
      final jsonNoFinding = {
        'success': true,
        'data': {
          'analysis_id': 'no-finding-test',
          'generated_at': '2026-12-08T20:00:00.000Z',
          'model_version': '2.0.0',
          'prediction': {
            'prediction': 'Likely to Succeed',
            'model_score': 0.576631,
            'score_type': 'uncalibrated_score',
            'disclaimer': {
              'ar': 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.',
            },
          },
        },
      };

      final model = AnalysisReportModel.fromJson(jsonNoFinding);

      expect(model.modelFinding, isNull);
      expect(model.featureImportance, isEmpty);
      expect(model.localizedPrediction, equals('مؤشر النموذج: احتمال مرجعي للنجاح'));
    });

    test('Warning handling for country_not_in_training_data', () {
      final jsonWithWarning = {
        'success': true,
        'data': {
          'analysis_id': 'warning-test',
          'generated_at': '2026-12-08T20:00:00.000Z',
          'model_version': '2.0.0',
          'prediction': {
            'prediction': 'Unlikely to Succeed',
            'model_score': 0.432228,
            'warnings': ['country_not_in_training_data'],
            'disclaimer': {
              'ar': 'درجة النموذج غير معايرة وليست نسبة نجاح مؤكدة.',
            },
          },
        },
      };

      final model = AnalysisReportModel.fromJson(jsonWithWarning);

      expect(model.isCountryNotInTrainingData, isTrue);
      expect(model.warnings, contains('country_not_in_training_data'));
    });
  });
}
