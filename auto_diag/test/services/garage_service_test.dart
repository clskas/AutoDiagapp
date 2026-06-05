import 'package:flutter_test/flutter_test.dart';
import 'package:auto_diag/services/garage_service.dart';

void main() {
  group('GarageService', () {
    late GarageService service;

    setUp(() {
      service = GarageService();
    });

    test('contains garages', () {
      expect(service.all.length, greaterThan(0));
    });

    test('search by city', () {
      final results = service.search('Paris');
      expect(results, isNotEmpty);
      expect(results.every((g) => g.city.contains('Paris')), true);
    });

    test('search by specialty', () {
      final results = service.search('hybride');
      expect(results, isNotEmpty);
    });

    test('search by brand', () {
      final results = service.search('BMW');
      expect(results, isNotEmpty);
      expect(results.any((g) => g.brands.any((b) => b.contains('BMW'))), true);
    });

    test('empty search returns all', () {
      final results = service.search('');
      expect(results.length, service.all.length);
    });

    test('filterByCity returns garages in that city', () {
      final results = service.filterByCity('Paris');
      expect(results, isNotEmpty);
      expect(results.every((g) => g.city == 'Paris'), true);
    });

    test('certifiedGarages only returns certified', () {
      final certified = service.certifiedGarages;
      expect(certified, isNotEmpty);
      expect(certified.every((g) => g.certified), true);
    });

    test('availableCities returns sorted cities', () {
      final cities = service.availableCities;
      expect(cities, contains('Paris'));
      expect(cities, contains('Lyon'));
      expect(cities, contains('Marseille'));
      expect(cities.first, 'Bordeaux');
    });

    test('Garage fields are populated', () {
      final garage = service.all.first;
      expect(garage.id, isNotEmpty);
      expect(garage.name, isNotEmpty);
      expect(garage.address, isNotEmpty);
      expect(garage.phone, isNotEmpty);
      expect(garage.rating, greaterThan(0));
      expect(garage.specialties, isNotEmpty);
      expect(garage.hours, isNotEmpty);
    });
  });
}
