import 'package:flutter_test/flutter_test.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/validators.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats positive and negative PKR amounts cleanly', () {
      expect(CurrencyFormatter.formatPkr(0), 'Rs. 0');
      expect(CurrencyFormatter.formatPkr(1350), 'Rs. 1,350');
      expect(CurrencyFormatter.formatPkr(18500), 'Rs. 18,500');
      expect(CurrencyFormatter.formatPkr(-250), '-Rs. 250');
    });

    test('computes discount percentage accurately', () {
      expect(CurrencyFormatter.discountPercent(2000, 1500), 25);
      expect(CurrencyFormatter.discountPercent(2000, 2000), 0);
      expect(CurrencyFormatter.discountPercent(2000, null), 0);
      expect(CurrencyFormatter.discountPercent(0, 100), 0);
    });
  });

  group('Validators', () {
    test('validates emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('ayesha@nakhlaandco.pk'), isNull);
    });

    test('validates Pakistan phone numbers', () {
      expect(Validators.pakistanPhone('03001234567'), isNull);
      expect(Validators.pakistanPhone('+923001234567'), isNull);
      expect(Validators.pakistanPhone('0300-123-4567'), isNull);
      expect(Validators.pakistanPhone('12345'), isNotNull);
      expect(Validators.pakistanPhone(''), isNotNull);
    });

    test('validates passwords', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('StrongPass1!'), isNull);
    });
  });
}
