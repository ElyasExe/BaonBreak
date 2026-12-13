import '../logic/money.dart';
import 'meal_category.dart';

class FoodExpense {
  const FoodExpense({
    required this.id,
    required this.foodName,
    required this.amount,
    required this.mealCategory,
    required this.date,
  });

  /// Document id. Empty for a purchase that has not been saved yet.
  final String id;
  final String foodName;
  final double amount;
  final MealCategory mealCategory;
  final DateTime date;

  String get formattedAmount => peso(amount);

  bool occursOn(DateTime day) =>
      date.year == day.year && date.month == day.month && date.day == day.day;

  FoodExpense copyWith({String? id}) => FoodExpense(
    id: id ?? this.id,
    foodName: foodName,
    amount: amount,
    mealCategory: mealCategory,
    date: date,
  );

  Map<String, Object> toMap() => {
    'foodName': foodName,
    'amount': amount,
    'category': mealCategory.label,
    'date': date.toIso8601String(),
  };

  factory FoodExpense.fromMap(String id, Map<String, dynamic> map) =>
      FoodExpense(
        id: id,
        foodName: (map['foodName'] as String?) ?? '',
        amount: ((map['amount'] as num?) ?? 0).toDouble(),
        mealCategory: MealCategory.fromLabel(map['category'] as String?),
        date:
            DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
      );
}
