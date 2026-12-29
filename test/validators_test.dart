import 'package:coffee_supply_platform/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidators', () {
    test('validateBusinessName rejects empty and short values', () {
      expect(AppValidators.validateBusinessName(''), isNotNull);
      expect(AppValidators.validateBusinessName('  '), isNotNull);
      expect(AppValidators.validateBusinessName('AB'), isNotNull);
      expect(AppValidators.validateBusinessName('Kedai Senja'), isNull);
    });

    test('validateEmail accepts valid email and rejects invalid formats', () {
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('bukan-email'), isNotNull);
      expect(AppValidators.validateEmail('a@b'), isNotNull);
      expect(AppValidators.validateEmail('owner@kopisenja.id'), isNull);
    });

    test('validatePassword enforces minimum 6 characters', () {
      expect(AppValidators.validatePassword(''), isNotNull);
      expect(AppValidators.validatePassword('12345'), isNotNull);
      expect(AppValidators.validatePassword('123456'), isNull);
    });

    test('validateRecipient rejects empty, short, and symbol-only inputs', () {
      expect(AppValidators.validateRecipient(null), isNotNull);
      expect(AppValidators.validateRecipient('  '), isNotNull);
      expect(AppValidators.validateRecipient('A'), isNotNull);
      expect(AppValidators.validateRecipient('!!!@@@'), isNotNull);
      expect(AppValidators.validateRecipient('Kopi Nusantara'), isNull);
    });

    test('validateAddress enforces minimum length and letter content', () {
      expect(AppValidators.validateAddress(''), isNotNull);
      expect(AppValidators.validateAddress('Jl. 12'), isNotNull);
      expect(AppValidators.validateAddress('123456789012'), isNotNull);
      expect(
        AppValidators.validateAddress('Jl. Melati No. 12, Semarang'),
        isNull,
      );
    });
  });
}
