import 'package:flutter_application_1/logic/baon_math.dart';
import 'package:flutter_application_1/models/food_expense.dart';
import 'package:flutter_application_1/models/meal_category.dart';
import 'package:flutter_test/flutter_test.dart';

FoodExpense buy(double amount, DateTime date, [MealCategory? category]) =>
    FoodExpense(
      id: '',
      foodName: 'x',
      amount: amount,
      mealCategory: category ?? MealCategory.lunch,
      date: date,
    );

void main() {
  final now = DateTime(2026, 12, 9, 12);

  group('budgetStatus (spending alert)', () {
    test('green while 30% or more is left', () {
      expect(budgetStatus(150, 0), BudgetStatus.plenty);
      expect(budgetStatus(150, 105), BudgetStatus.plenty); // exactly 30% left
    });
    test('yellow under 30% left', () {
      expect(budgetStatus(150, 106), BudgetStatus.low);
      expect(budgetStatus(150, 150), BudgetStatus.low);
    });
    test('red when exceeded', () {
      expect(budgetStatus(150, 150.01), BudgetStatus.exceeded);
    });
  });

  group('savingsSummary (savings challenge)', () {
    test('counts leftovers of finished days only, overspending saves 0', () {
      final summary = savingsSummary(
        [
          buy(90, DateTime(2026, 12, 7, 8)),
          buy(30, DateTime(2026, 12, 7, 12)), // Dec 7: 120 spent -> 30 saved
          buy(170, DateTime(2026, 12, 8, 12)), // Dec 8: over -> 0 saved
          buy(10, now), // today: not counted yet
        ],
        150,
        now,
      );
      expect(summary.days.map((d) => d.day), [
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 7),
      ]);
      expect(summary.days.map((d) => d.saved), [0, 30]);
      expect(summary.totalSaved, 30);
      expect(underBudgetStreak(summary, 150), 0);
    });

    test('streak counts consecutive under-budget days from the newest', () {
      final summary = savingsSummary(
        [
          buy(100, DateTime(2026, 12, 8)),
          buy(120, DateTime(2026, 12, 5)),
          buy(200, DateTime(2026, 12, 4)),
        ],
        150,
        now,
      );
      expect(underBudgetStreak(summary, 150), 2);
    });
  });

  test('inPeriod and categoryTotals', () {
    final expenses = [
      buy(60, now, MealCategory.lunch),
      buy(25, now, MealCategory.drinks),
      buy(35, DateTime(2026, 12, 5), MealCategory.afternoonSnacks),
      buy(50, DateTime(2026, 11, 20), MealCategory.breakfast),
    ];
    double total(BreakdownPeriod p) =>
        inPeriod(expenses, p, now).fold(0.0, (s, e) => s + e.amount);
    expect(total(BreakdownPeriod.today), 85);
    expect(total(BreakdownPeriod.week), 120);
    expect(total(BreakdownPeriod.all), 170);

    final totals = categoryTotals(expenses);
    expect(totals[MealCategory.lunch], 60);
    expect(totals[MealCategory.afternoonSnacks], 35);
    expect(totals[MealCategory.morningSnacks], 0);
  });
}
