import 'package:material_ui/material_ui.dart';

import '../logic/baon_math.dart';
import '../logic/money.dart';

/// Green / yellow / red for the spending alert.
Color statusColor(BuildContext context, BudgetStatus status) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (status) {
    BudgetStatus.plenty =>
      dark ? const Color(0xFF5BD08F) : const Color(0xFF2E8B57),
    BudgetStatus.low =>
      dark ? const Color(0xFFF2C14E) : const Color(0xFFB7860B),
    BudgetStatus.exceeded => Theme.of(context).colorScheme.error,
  };
}

/// Baon Survival Meter: how much of today's food budget is still available,
/// with a spending alert that turns yellow under 30% and red when exceeded.
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.budget,
    required this.spent,
  });

  final double budget;
  final double spent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remaining = budget - spent;
    final left = budget <= 0 ? 0.0 : (remaining / budget).clamp(0.0, 1.0);
    final status = budgetStatus(budget, spent);
    final color = statusColor(context, status);

    final (icon, alert) = switch (status) {
      BudgetStatus.plenty => (
        Icons.sentiment_satisfied_alt_outlined,
        'Plenty of baon left. Nice pacing!',
      ),
      BudgetStatus.low => (
        Icons.warning_amber_rounded,
        'Less than 30% left. Go easy on snacks.',
      ),
      BudgetStatus.exceeded => (
        Icons.error_outline,
        'Budget exceeded by ${peso(-remaining)}.',
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'BAON SURVIVAL METER',
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.account_balance_wallet_outlined, color: color),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              peso(remaining),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text('remaining today', style: theme.textTheme.bodySmall),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: left),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, child) => LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: color,
                  semanticsLabel: 'Baon left',
                  semanticsValue: '${(left * 100).round()}%',
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(left * 100).round()}% of your baon left',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _Figure(label: 'Daily budget', value: budget),
                _Figure(label: 'Spent', value: spent),
                _Figure(label: 'Remaining', value: remaining, color: color),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alert,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});

  final String label;
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(
          peso(value, 0),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700, color: color),
        ),
      ],
    ),
  );
}
