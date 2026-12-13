import 'package:material_ui/material_ui.dart';

import '../logic/dates.dart';
import '../models/food_expense.dart';

class ExpenseListTile extends StatelessWidget {
  const ExpenseListTile({
    super.key,
    required this.expense,
    required this.onOpen,
    this.heroEnabled = true,
    this.showDate = true,
    this.onDelete,
  });

  final FoodExpense expense;
  final bool heroEnabled;

  /// Off where the list is already grouped under a date heading.
  final bool showDate;
  final VoidCallback onOpen;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onOpen,
        onLongPress: onDelete,
        leading: HeroMode(
          enabled: heroEnabled,
          child: Hero(
            tag: expense.id,
            child: Image.asset(expense.mealCategory.imagePath, width: 44),
          ),
        ),
        title: Text(
          expense.foodName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          showDate
              ? '${expense.mealCategory.label} • '
                    '${friendlyDate(context, expense.date)}'
              : expense.mealCategory.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          expense.formattedAmount,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
