import 'package:material_ui/material_ui.dart';

import '../logic/baon_math.dart';
import '../logic/dates.dart';
import '../logic/money.dart';
import '../models/food_expense.dart';
import '../widgets/expense_list_tile.dart';

/// All purchases, grouped by day with each day's total.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.expenses,
    required this.onDelete,
    required this.onOpen,
    required this.active,
  });

  final List<FoodExpense> expenses;
  final ValueChanged<String> onDelete;
  final ValueChanged<FoodExpense> onOpen;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...expenses]..sort((a, b) => b.date.compareTo(a.date));

    // Flatten into rows: a day header followed by that day's purchases.
    final rows = <Object>[];
    DateTime? currentDay;
    for (final expense in sorted) {
      final day = dayOf(expense.date);
      if (day != currentDay) {
        currentDay = day;
        rows.add(day);
      }
      rows.add(expense);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: rows.length + 1 + (rows.isEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expense history',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sorted.isEmpty
                      ? 'Everything you log shows up here.'
                      : 'Tap a purchase to see or edit it. Swipe left or '
                            'press and hold to delete.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          );
        }
        if (rows.isEmpty) return const _EmptyHistory();

        final row = rows[index - 1];
        if (row is DateTime) {
          return _DayHeader(day: row, total: spentOn(sorted, row));
        }
        final expense = row as FoodExpense;
        return Dismissible(
          key: ValueKey(expense.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmDelete(context, expense),
          onDismissed: (_) => onDelete(expense.id),
          background: Container(
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsetsDirectional.only(end: 22),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              Icons.delete_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
          child: ExpenseListTile(
            expense: expense,
            heroEnabled: active,
            showDate: false,
            onOpen: () => onOpen(expense),
            onDelete: () async {
              if (await _confirmDelete(context, expense)) onDelete(expense.id);
            },
          ),
        );
      },
    );
  }

  Future<bool> _confirmDelete(BuildContext context, FoodExpense expense) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete purchase?'),
            content: Text(
              'Remove "${expense.foodName}" (${expense.formattedAmount}) '
              'from your history?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.total});

  final DateTime day;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = friendlyDate(context, day);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${peso(total)} spent',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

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
            'Add a food expense to get started.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
