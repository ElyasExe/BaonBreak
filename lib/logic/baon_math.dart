import '../models/food_expense.dart';
import '../models/meal_category.dart';
import '../models/savings_entry.dart';

/// Spending alert level for one day.
enum BudgetStatus {
  /// 30% or more of the day's baon is left.
  plenty,

  /// Less than 30% left, but not over budget.
  low,

  /// Spent more than the daily budget.
  exceeded,
}

BudgetStatus budgetStatus(double budget, double spent) {
  final remaining = budget - spent;
  if (remaining < 0) return BudgetStatus.exceeded;
  if (budget <= 0 || remaining < budget * 0.3) return BudgetStatus.low;
  return BudgetStatus.plenty;
}

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

double spentOn(Iterable<FoodExpense> expenses, DateTime day) => expenses
    .where((expense) => expense.occursOn(day))
    .fold(0.0, (sum, expense) => sum + expense.amount);

/// One finished school day in the savings challenge.
class SavingsDay {
  const SavingsDay(this.day, this.spent, this.saved);
  final DateTime day;
  final double spent;
  final double saved;
}

class SavingsSummary {
  const SavingsSummary(this.days, this.totalSaved);

  /// Finished school days, newest first.
  final List<SavingsDay> days;
  final double totalSaved;
}

/// Savings from finished school days. A school day is any day before today
/// with at least one recorded purchase; what is left of [dailyBudget] that day
/// counts as saved. Overspent days save nothing (they don't subtract).
SavingsSummary savingsSummary(
  Iterable<FoodExpense> expenses,
  double dailyBudget,
  DateTime now,
) {
  final today = dayOf(now);
  final totals = <DateTime, double>{};
  for (final expense in expenses) {
    final day = dayOf(expense.date);
    if (!day.isBefore(today)) continue;
    totals[day] = (totals[day] ?? 0) + expense.amount;
  }
  final days = [
    for (final entry in totals.entries)
      SavingsDay(
        entry.key,
        entry.value,
        (dailyBudget - entry.value).clamp(0, double.infinity).toDouble(),
      ),
  ]..sort((a, b) => b.day.compareTo(a.day));
  final total = days.fold(0.0, (sum, day) => sum + day.saved);
  return SavingsSummary(days, total);
}

/// Consecutive finished school days (newest first) that stayed within budget.
int underBudgetStreak(SavingsSummary summary, double dailyBudget) {
  var streak = 0;
  for (final day in summary.days) {
    if (day.spent > dailyBudget) break;
    streak++;
  }
  return streak;
}

enum BreakdownPeriod { today, week, all }

extension BreakdownPeriodLabel on BreakdownPeriod {
  String get label => switch (this) {
    BreakdownPeriod.today => 'Today',
    BreakdownPeriod.week => 'Last 7 days',
    BreakdownPeriod.all => 'All time',
  };

  /// Fits after "spent ...": "spent today", "spent in the last 7 days".
  String get phrase => switch (this) {
    BreakdownPeriod.today => 'today',
    BreakdownPeriod.week => 'in the last 7 days',
    BreakdownPeriod.all => 'in total',
  };

  /// Shorter label for the period selector, so it fits small phones.
  String get shortLabel => switch (this) {
    BreakdownPeriod.today => 'Today',
    BreakdownPeriod.week => '7 days',
    BreakdownPeriod.all => 'All',
  };
}

/// Purchases inside [period]. "This week" is the last 7 days including today.
Iterable<FoodExpense> inPeriod(
  Iterable<FoodExpense> expenses,
  BreakdownPeriod period,
  DateTime now,
) {
  final today = dayOf(now);
  return switch (period) {
    BreakdownPeriod.today => expenses.where((e) => e.occursOn(now)),
    BreakdownPeriod.week => expenses.where(
      (e) => !dayOf(e.date).isBefore(today.subtract(const Duration(days: 6))),
    ),
    BreakdownPeriod.all => expenses,
  };
}

Map<MealCategory, double> categoryTotals(Iterable<FoodExpense> expenses) => {
  for (final category in MealCategory.values)
    category: expenses
        .where((expense) => expense.mealCategory == category)
        .fold(0.0, (sum, expense) => sum + expense.amount),
};

/// Everything the student has set aside toward the savings goal.
double totalSavings(Iterable<SavingsEntry> entries) =>
    entries.fold(0.0, (sum, entry) => sum + entry.amount);

/// "1 day", "3 days".
String plural(int count, String word) => '$count $word${count == 1 ? '' : 's'}';
