import 'package:flutter_test/flutter_test.dart';
import 'package:fixhub_customer/features/services/domain/service_issue_options.dart';

void main() {
  group('ServiceIssueOptions', () {
    test('returns distinct issue lists for different electrical services', () {
      final fanIssues = ServiceIssueOptions.forService(
        slug: 'fan-repair',
        serviceName: 'Fan Repair',
        categoryName: 'Electrical',
      );
      final switchIssues = ServiceIssueOptions.forService(
        slug: 'switch-socket',
        serviceName: 'Switch & Socket',
        categoryName: 'Electrical',
      );
      final wiringIssues = ServiceIssueOptions.forService(
        slug: 'wiring',
        serviceName: 'Wiring',
        categoryName: 'Electrical',
      );
      final mcbIssues = ServiceIssueOptions.forService(
        slug: 'mcb-fuse',
        serviceName: 'MCB & Fuse',
        categoryName: 'Electrical',
      );
      final lightIssues = ServiceIssueOptions.forService(
        slug: 'light-installation',
        serviceName: 'Light Installation',
        categoryName: 'Electrical',
      );
      final inverterIssues = ServiceIssueOptions.forService(
        slug: 'inverter-stabilizer',
        serviceName: 'Inverter & Stabilizer',
        categoryName: 'Electrical',
      );

      final allSets = [
        fanIssues,
        switchIssues,
        wiringIssues,
        mcbIssues,
        lightIssues,
        inverterIssues,
      ];

      for (var i = 0; i < allSets.length; i++) {
        expect(allSets[i], isNotEmpty);
        for (var j = i + 1; j < allSets.length; j++) {
          expect(allSets[i], isNot(equals(allSets[j])));
        }
      }
    });

    test('returns category-specific options for plumbing and AC', () {
      final acIssues = ServiceIssueOptions.forService(
        serviceName: 'AC Split Servicing',
        categoryName: 'AC Service',
      );
      final plumbingIssues = ServiceIssueOptions.forService(
        serviceName: 'Tap Repair',
        categoryName: 'Plumbing',
      );

      expect(acIssues, contains('Low cooling'));
      expect(plumbingIssues, contains('Tap or pipe leakage'));
      expect(acIssues, isNot(equals(plumbingIssues)));
    });
  });
}

