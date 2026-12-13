import 'package:material_ui/material_ui.dart';

import '../logic/baon_math.dart';
import '../logic/dates.dart';
import '../logic/money.dart';
import '../models/food_expense.dart';
import '../models/meal_category.dart';
import '../models/savings_entry.dart';
import '../models/user_profile.dart';

/// "Where did my baon go?" breakdown plus the Baon Savings Challenge.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({
    super.key,
    required this.profile,
    required this.expenses,
    required this.savings,
    required this.onAddSavings,
    required this.onDeleteSavings,
  });

  final UserProfile profile;
  final List<FoodExpense> expenses;
  final List<SavingsEntry> savings;
  final VoidCallback onAddSavings;
  final ValueChanged<SavingsEntry> onDeleteSavings;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  BreakdownPeriod _period = BreakdownPeriod.week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Insights',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'See where your baon goes and how much you are saving.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        _BreakdownCard(
          period: _period,
          onPeriodChanged: (period) => setState(() => _period = period),
          expenses: inPeriod(widget.expenses, _period, now).toList(),
        ),
        const SizedBox(height: 14),
        _SavingsChallengeCard(
          profile: widget.profile,
          summary: savingsSummary(
            widget.expenses,
            widget.profile.dailyBudget,
            now,
          ),
          savings: widget.savings,
          todaySpent: spentOn(widget.expenses, now),
          onAddSavings: widget.onAddSavings,
          onDeleteSavings: widget.onDeleteSavings,
        ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.period,
    required this.onPeriodChanged,
    required this.expenses,
  });

  final BreakdownPeriod period;
  final ValueChanged<BreakdownPeriod> onPeriodChanged;
  final List<FoodExpense> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = categoryTotals(expenses);
    final total = totals.values.fold(0.0, (sum, amount) => sum + amount);
    final max = totals.values.fold(0.0, (m, a) => a > m ? a : m);
    final top = total <= 0
        ? null
        : totals.entries.reduce((a, b) => b.value > a.value ? b : a);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WHERE DID MY BAON GO?',
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<BreakdownPeriod>(
                showSelectedIcon: false,
                segments: [
                  for (final p in BreakdownPeriod.values)
                    ButtonSegment(
                      value: p,
                      label: Text(p.shortLabel, maxLines: 1),
                      tooltip: p.label,
                    ),
                ],
                selected: {period},
                onSelectionChanged: (selection) =>
                    onPeriodChanged(selection.first),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              peso(total),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('spent ${period.phrase}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 18),
            SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final category in MealCategory.values)
                    Expanded(
                      child: _Bar(
                        category: category,
                        amount: totals[category]!,
                        fraction: max <= 0 ? 0 : totals[category]! / max,
                        highlight: category == top?.key,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    top == null
                        ? (period == BreakdownPeriod.all
                              ? 'No purchases yet.'
                              : 'No purchases ${period.phrase} yet.')
                        : '${top.key.label} takes the biggest share: '
                              '${(top.value / total * 100).round()}% '
                              '(${peso(top.value, 0)}).',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.category,
    required this.amount,
    required this.fraction,
    required this.highlight,
  });

  final MealCategory category;
  final double amount;
  final double fraction;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = highlight
        ? theme.colorScheme.primary
        : theme.colorScheme.primary.withValues(alpha: 0.45);
    return Semantics(
      label: '${category.label}: ${peso(amount)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              amount > 0 ? peso(amount, 0) : '',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(end: fraction),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, _) => Container(
                height: 4 + 100 * value,
                decoration: BoxDecoration(
                  color: amount > 0
                      ? color
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 30,
              // Up to two short lines, the same size under every bar.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: Text(
                  category.shortLabel.replaceAll(' ', '\n'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(height: 1.15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingsChallengeCard extends StatelessWidget {
  const _SavingsChallengeCard({
    required this.profile,
    required this.summary,
    required this.savings,
    required this.todaySpent,
    required this.onAddSavings,
    required this.onDeleteSavings,
  });

  final UserProfile profile;
  final SavingsSummary summary;
  final List<SavingsEntry> savings;
  final double todaySpent;
  final VoidCallback onAddSavings;
  final ValueChanged<SavingsEntry> onDeleteSavings;

  Future<void> _confirmDelete(BuildContext context, SavingsEntry entry) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove savings?'),
        content: Text(
          'Remove ${peso(entry.amount)} from your savings? '
          'Your goal progress goes down by that amount.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok ?? false) onDeleteSavings(entry);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = profile.savingsGoal;
    final saved = totalSavings(savings);
    final progress = goal <= 0 ? 0.0 : (saved / goal).clamp(0.0, 1.0);
    final todayLeft = profile.dailyBudget - todaySpent;
    final streak = underBudgetStreak(summary, profile.dailyBudget);
    final recent = savings.take(5).toList();
    final reached = saved >= goal && goal > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BAON SAVINGS CHALLENGE',
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  reached ? Icons.emoji_events : Icons.savings_outlined,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox.square(
                  dimension: 92,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: progress),
                        duration: const Duration(milliseconds: 400),
                        builder: (context, value, _) =>
                            CircularProgressIndicator(
                              value: value,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                              semanticsLabel: 'Savings goal progress',
                              semanticsValue: '${(progress * 100).round()}%',
                            ),
                      ),
                      Center(
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          peso(saved),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'saved of your ${peso(goal, 0)} goal',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        reached
                            ? 'Goal reached! Set a bigger one in Profile.'
                            : '${peso(goal - saved, 0)} to go',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAddSavings,
              icon: const Icon(Icons.add),
              label: const Text('Add savings'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  icon: Icons.today_outlined,
                  text: todayLeft >= 0
                      ? 'Today: ${peso(todayLeft, 0)} baon left to save'
                      : 'Today: over budget',
                ),
                _Chip(
                  icon: Icons.local_fire_department_outlined,
                  text: '${plural(streak, 'day')} under budget',
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 4),
            Text(
              'Recent savings',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Nothing saved yet. Each time you set aside part of your '
                  'baon, tap Add savings to count it toward your goal.',
                  style: theme.textTheme.bodySmall,
                ),
              )
            else ...[
              for (final entry in recent)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    entry.note.isEmpty ? 'Savings' : entry.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(friendlyDate(context, entry.date)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '+${peso(entry.amount)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove savings',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => _confirmDelete(context, entry),
                      ),
                    ],
                  ),
                ),
              if (savings.length > recent.length)
                Text(
                  'and ${savings.length - recent.length} more '
                  '(total ${peso(saved)})',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.labelMedium),
        ),
      ],
    ),
  );
}
