import 'package:material_ui/material_ui.dart';

import '../models/food_expense.dart';
import 'add_expense_screen.dart';

class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({super.key, required this.expense});

  static const routeName = '/expense';
  final FoodExpense expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Hero(
                    tag: expense.id,
                    child: Image.asset(
                      expense.mealCategory.imagePath,
                      width: 104,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    expense.foodName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    expense.formattedAmount,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.restaurant_menu_outlined),
                    title: const Text('Meal category'),
                    trailing: Text(
                      expense.mealCategory.label,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Date'),
                    trailing: Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(expense.date),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit purchase'),
            onPressed: () async {
              final result = await Navigator.push<FoodExpense>(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    appBar: AppBar(title: const Text('Edit purchase')),
                    body: AddExpenseScreen(
                      initialExpense: expense,
                      onSave: (updated) => Navigator.pop(context, updated),
                    ),
                  ),
                ),
              );
              if (context.mounted && result != null) {
                Navigator.pop(context, result);
              }
            },
          ),
        ],
      ),
    );
  }
}
