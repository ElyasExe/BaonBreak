import 'package:flutter_application_1/logic/baon_math.dart';
import 'package:flutter_application_1/logic/money.dart';
import 'package:flutter_application_1/models/savings_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('peso adds thousands separators and a leading minus', () {
    expect(peso(0), '₱0.00');
    expect(peso(150), '₱150.00');
    expect(peso(1250.5), '₱1,250.50');
    expect(peso(1234567, 0), '₱1,234,567');
    expect(peso(-20), '-₱20.00');
    expect(peso(-0.001), '₱0.00');
  });

  test('parseAmount and validateAmount', () {
    expect(parseAmount('1,250.50'), 1250.5);
    expect(parseAmount('₱ 20'), 20);
    expect(parseAmount('abc'), isNull);
    expect(validateAmount(''), 'Enter an amount greater than zero.');
    expect(validateAmount('0'), 'Enter an amount greater than zero.');
    expect(validateAmount('12.345'), 'Use at most 2 decimal places.');
    expect(validateAmount('2000000'), 'That amount is too large.');
    expect(validateAmount('12.50'), isNull);
  });

  test('totalSavings and plural', () {
    final now = DateTime(2026, 12, 13);
    expect(totalSavings(const []), 0);
    expect(
      totalSavings([
        SavingsEntry(amount: 40, date: now),
        SavingsEntry(amount: 15.5, date: now),
      ]),
      55.5,
    );
    expect(plural(1, 'day'), '1 day');
    expect(plural(3, 'day'), '3 days');
  });
}
