import 'package:material_ui/material_ui.dart';

import '../logic/baon_math.dart';
import '../logic/money.dart';
import '../models/food_expense.dart';
import '../models/savings_entry.dart';
import '../models/user_profile.dart';
import '../widgets/budget_progress_card.dart';
import '../widgets/expense_list_tile.dart';
import '../widgets/app_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.spent,
    required this.expenses,
    required this.onAddExpense,
    required this.onOpen,
    required this.heroEnabled,
    required this.savings,
    required this.onAddSavings,
    required this.onOpenProfile,
  });

  final UserProfile profile;
  final double spent;

  /// Newest first.
  final List<FoodExpense> expenses;
  final VoidCallback onAddExpense;
  final ValueChanged<FoodExpense> onOpen;
  final bool heroEnabled;
  final List<SavingsEntry> savings;
  final VoidCallback onAddSavings;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = expenses.take(3).toList();
    final firstName = profile.name.trim().split(' ').first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Row(
          children: [
            const AppLogo(size: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    firstName.isEmpty ? 'BaonBreak' : 'Hi, $firstName!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Make your baon last until uwian.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Tooltip(
              message: 'Open profile',
              child: InkResponse(
                onTap: onOpenProfile,
                radius: 26,
                child: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    profile.initials,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        BudgetProgressCard(budget: profile.dailyBudget, spent: spent),
        const SizedBox(height: 12),
        _SavingsGoalTile(
          saved: totalSavings(savings),
          goal: profile.savingsGoal,
          onAdd: onAddSavings,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent purchases',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              plural(expenses.length, 'purchase'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          const _EmptyPurchases()
        else
          ...recent.map(
            (expense) => ExpenseListTile(
              expense: expense,
              heroEnabled: heroEnabled,
              onOpen: () => onOpen(expense),
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: onAddExpense,
          icon: const Icon(Icons.add),
          label: const Text('Add food expense'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}

class _SavingsGoalTile extends StatelessWidget {
  const _SavingsGoalTile({
    required this.saved,
    required this.goal,
    required this.onAdd,
  });

  final double saved;
  final double goal;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = goal <= 0 ? 0.0 : (saved / goal).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(
              saved >= goal && goal > 0
                  ? Icons.emoji_events
                  : Icons.savings_outlined,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Savings: ${peso(saved, 0)} of ${peso(goal, 0)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      semanticsLabel: 'Savings goal progress',
                      semanticsValue: '${(progress * 100).round()}%',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            IconButton.filledTonal(
              tooltip: 'Add savings',
              onPressed: onAdd,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPurchases extends StatelessWidget {
  const _EmptyPurchases();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 34),
          const SizedBox(height: 8),
          const Text('No purchases yet'),
          Text(
            'Add your first food expense to get started.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
