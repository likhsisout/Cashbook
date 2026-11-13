import 'package:cashbook/models/recurring_transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rent = RecurringTransaction(
    title: 'Rent',
    amount: 8000,
    type: 'expense',
    category: 'Rent',
    dayOfMonth: 31,
  );

  test('day 31 is due on the last day of a shorter month', () {
    expect(rent.isDueForMonth(DateTime(2027, 2, 27)), isFalse);
    expect(rent.isDueForMonth(DateTime(2027, 2, 28)), isTrue);
    expect(rent.isDueForMonth(DateTime(2026, 11, 30)), isTrue);
  });

  test('day 31 still waits for the 31st in a long month', () {
    expect(rent.isDueForMonth(DateTime(2026, 12, 30)), isFalse);
    expect(rent.isDueForMonth(DateTime(2026, 12, 31)), isTrue);
  });

  test('an entry already applied this month is not due again', () {
    final applied = rent.copyWith(lastAppliedMonth: '2027-02');
    expect(applied.isDueForMonth(DateTime(2027, 2, 28)), isFalse);
  });
}
