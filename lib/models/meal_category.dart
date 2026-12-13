/// When in the school day a purchase happened.
class MealCategory {
  const MealCategory(this.label, this.image, [String? shortLabel])
    : shortLabel = shortLabel ?? label;

  final String label;
  final String image;

  /// Compact name for chart labels.
  final String shortLabel;

  static const breakfast = MealCategory('Breakfast', 'rice', 'Break-\nfast');
  static const morningSnacks = MealCategory(
    'Morning snacks',
    'snack',
    'AM snacks',
  );
  static const lunch = MealCategory('Lunch', 'rice');
  static const afternoonSnacks = MealCategory(
    'Afternoon snacks',
    'snack',
    'PM snacks',
  );
  static const drinks = MealCategory('Drinks', 'drink');
  static const other = MealCategory('Other', 'snack');
  static const values = [
    breakfast,
    morningSnacks,
    lunch,
    afternoonSnacks,
    drinks,
    other,
  ];

  String get imagePath => 'assets/images/$image.png';

  /// Looks a category up by its label; unknown labels fall back to [other].
  static MealCategory fromLabel(String? label) => values.firstWhere(
    (category) => category.label == label,
    orElse: () => other,
  );
}
