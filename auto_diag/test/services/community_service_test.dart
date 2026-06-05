import 'package:flutter_test/flutter_test.dart';
import 'package:auto_diag/services/community_service.dart';

void main() {
  group('CommunityService', () {
    late CommunityService service;

    setUp(() {
      service = CommunityService();
    });

    test('contains known issues', () {
      expect(service.totalIssues, greaterThan(0));
    });

    test('availableMakes returns sorted brands', () {
      final makes = service.availableMakes;
      expect(makes, contains('Toyota'));
      expect(makes, contains('Peugeot'));
      expect(makes, contains('Renault'));
      expect(makes, contains('Honda'));
      expect(makes, contains('Volkswagen'));
      expect(makes, contains('BMW'));
      expect(makes, contains('Mercedes'));
      expect(makes, contains('Ford'));
      expect(makes[0], 'BMW');
    });

    test('getForVehicle returns issues for matching make/model/year', () {
      final issues = service.getForVehicle('Toyota', 'Corolla', 2012);
      expect(issues, isNotEmpty);
      expect(issues.every((i) => i.make == 'Toyota'), true);
    });

    test('getForVehicle returns empty for unknown model', () {
      final issues = service.getForVehicle('Toyota', 'Supra', 2020);
      expect(issues, isEmpty);
    });

    test('search finds issues by symptom', () {
      final results = service.search('direction');
      expect(results, isNotEmpty);
    });

    test('search finds issues by make', () {
      final results = service.search('BMW');
      expect(results, isNotEmpty);
      expect(results.every((i) => i.make == 'BMW'), true);
    });

    test('search returns empty for gibberish', () {
      final results = service.search('zzzznonexistent');
      expect(results, isEmpty);
    });

    test('getByMake returns only issues for that make', () {
      final issues = service.getByMake('Renault');
      expect(issues, isNotEmpty);
      expect(issues.every((i) => i.make == 'Renault'), true);
    });

    test('getModelsForMake returns models for a make', () {
      final models = service.getModelsForMake('Toyota');
      expect(models, contains('Corolla'));
      expect(models, contains('Yaris'));
    });

    test('KnownIssue fields are correct', () {
      final issues = service.getForVehicle('Toyota', 'Corolla', 2012);
      final issue = issues.first;
      expect(issue.id, isNotEmpty);
      expect(issue.title, isNotEmpty);
      expect(issue.symptom, isNotEmpty);
      expect(issue.cause, isNotEmpty);
      expect(issue.solution, isNotEmpty);
      expect(issue.severity, anyOf('r', 'o', 'b'));
      expect(issue.frequency, greaterThan(0));
      expect(issue.frequency, lessThanOrEqualTo(100));
    });
  });
}
