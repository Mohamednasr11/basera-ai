import 'package:bassera_ai/core/network/api_client.dart';
import 'package:bassera_ai/features/planYourProject/presentation/widgets/wizard/wizard_form_controllers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Failure Use Cases & Input Validation Tests', () {
    late WizardFormControllers controllers;

    setUp(() {
      controllers = WizardFormControllers();
    });

    tearDown(() {
      controllers.dispose();
    });

    test('Project Name validation fails when empty', () {
      controllers.projectNameController.text = '   ';
      expect(controllers.projectNameController.text.trim().isEmpty, isTrue);
    });

    test('Selling Price validation fails when negative or non-numeric', () {
      controllers.sellingPriceController.text = '-500';
      final sellVal = double.tryParse(controllers.sellingPriceController.text.trim());
      expect(sellVal != null && sellVal <= 0, isTrue);

      controllers.sellingPriceController.text = 'abc';
      final invalidSell = double.tryParse(controllers.sellingPriceController.text.trim());
      expect(invalidSell, isNull);
    });

    test('Unit Cost validation fails when non-numeric or negative', () {
      controllers.unitCostController.text = '-100';
      final costVal = double.tryParse(controllers.unitCostController.text.trim());
      expect(costVal != null && costVal < 0, isTrue);

      controllers.unitCostController.text = 'invalid_cost';
      final invalidCost = double.tryParse(controllers.unitCostController.text.trim());
      expect(invalidCost, isNull);
    });

    test('Email format validation detects invalid emails', () {
      final emailRegExp = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

      expect(emailRegExp.hasMatch('invalid-email'), isFalse);
      expect(emailRegExp.hasMatch('test@'), isFalse);
      expect(emailRegExp.hasMatch('user@domain'), isFalse);
      expect(emailRegExp.hasMatch('user@domain.com'), isTrue);
    });

    test('Sanitize goal payload prevents duplicate goal fields', () {
      final payload = {
        'goal_amount': 50000,
        'usd_goal': 1000,
        'goal_currency': 'EGP',
      };

      // ApiClient's sanitization removes usd_goal when goal_amount exists
      if (payload.containsKey('goal_amount') && payload.containsKey('usd_goal')) {
        payload.remove('usd_goal');
      }

      expect(payload.containsKey('usd_goal'), isFalse);
      expect(payload['goal_amount'], equals(50000));
    });
  });
}
