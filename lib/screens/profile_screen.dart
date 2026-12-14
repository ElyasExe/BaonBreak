import 'package:material_ui/material_ui.dart';

import '../logic/baon_math.dart';
import '../logic/money.dart';
import '../models/food_expense.dart';
import '../models/savings_entry.dart';
import '../models/user_profile.dart';

/// Profile dashboard: who you are, your spending stats, budget and savings
/// goal settings, dark mode and sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.expenses,
    required this.savings,
    required this.onSave,
    required this.dark,
    required this.onThemeChanged,
    required this.onSignOut,
  });

  final UserProfile profile;
  final List<FoodExpense> expenses;
  final List<SavingsEntry> savings;
  final ValueChanged<UserProfile> onSave;
  final bool dark;
  final ValueChanged<bool> onThemeChanged;
  final Future<void> Function() onSignOut;

  Future<void> _editProfile(BuildContext context) async {
    final updated = await showDialog<UserProfile>(
      context: context,
      builder: (_) => _EditProfileDialog(profile: profile),
    );
    if (updated != null) {
      onSave(updated);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile updated.')));
      }
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your purchases stay saved in your account. Log in again to see them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok ?? false) await onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final summary = savingsSummary(expenses, profile.dailyBudget, now);
    final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final schoolDays = expenses.map((e) => dayOf(e.date)).toSet().length;
    final average = schoolDays == 0 ? 0.0 : totalSpent / schoolDays;
    final totals = categoryTotals(expenses);
    final top = totalSpent <= 0
        ? null
        : totals.entries.reduce((a, b) => b.value > a.value ? b : a).key;
    final memberSince = profile.createdAt == null
        ? null
        : MaterialLocalizations.of(context).formatMonthYear(profile.createdAt!);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Profile',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    profile.initials,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name.isEmpty ? 'Student' : profile.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(profile.email, style: theme.textTheme.bodySmall),
                      if (profile.school.isNotEmpty)
                        Text(profile.school, style: theme.textTheme.bodySmall),
                      if (memberSince != null)
                        Text(
                          'Member since $memberSince',
                          style: theme.textTheme.labelSmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editProfile(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _Stat(
              icon: Icons.payments_outlined,
              label: 'Total spent',
              value: peso(totalSpent, 0),
            ),
            _Stat(
              icon: Icons.savings_outlined,
              label: 'Total saved',
              value: peso(totalSavings(savings), 0),
            ),
            _Stat(
              icon: Icons.calendar_month_outlined,
              label: 'Days tracked',
              value: '$schoolDays',
            ),
            _Stat(
              icon: Icons.av_timer_outlined,
              label: 'Average per day',
              value: peso(average, 0),
            ),
            _Stat(
              icon: Icons.restaurant_outlined,
              label: 'Top category',
              value: top?.label ?? '—',
            ),
            _Stat(
              icon: Icons.local_fire_department_outlined,
              label: 'Budget streak',
              value: plural(
                underBudgetStreak(summary, profile.dailyBudget),
                'day',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _BudgetSettingsCard(profile: profile, onSave: onSave),
        const SizedBox(height: 14),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: dark,
            onChanged: onThemeChanged,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => _confirmSignOut(context),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            foregroundColor: theme.colorScheme.error,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetSettingsCard extends StatefulWidget {
  const _BudgetSettingsCard({required this.profile, required this.onSave});

  final UserProfile profile;
  final ValueChanged<UserProfile> onSave;

  @override
  State<_BudgetSettingsCard> createState() => _BudgetSettingsCardState();
}

class _BudgetSettingsCardState extends State<_BudgetSettingsCard> {
  final _formKey = GlobalKey<FormState>();

  /// After a failed save, re-check fields as the user fixes them.
  bool _showErrors = false;
  late final _budget = TextEditingController(
    text: widget.profile.dailyBudget.toStringAsFixed(2),
  );
  late final _goal = TextEditingController(
    text: widget.profile.savingsGoal.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _budget.dispose();
    _goal.dispose();
    super.dispose();
  }

  static String? _positive(String? value) => validateAmount(value);

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _showErrors = true);
      return;
    }
    widget.onSave(
      widget.profile.copyWith(
        dailyBudget: parseAmount(_budget.text)!,
        savingsGoal: parseAmount(_goal.text)!,
      ),
    );
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Budget and savings goal updated.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          autovalidateMode: _showErrors
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BUDGET & SAVINGS GOAL',
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('dailyBudgetField'),
                controller: _budget,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Daily food allowance',
                  prefixText: '₱ ',
                ),
                validator: _positive,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('savingsGoalField'),
                controller: _goal,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Savings goal',
                  prefixText: '₱ ',
                  helperText: 'Target amount to set aside from your baon',
                  helperMaxLines: 2,
                ),
                validator: _positive,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  /// After a failed save, re-check fields as the user fixes them.
  bool _showErrors = false;
  late final _name = TextEditingController(text: widget.profile.name);
  late final _school = TextEditingController(text: widget.profile.school);

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit profile'),
    content: Form(
      key: _formKey,
      autovalidateMode: _showErrors
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Full name'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter your name.'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _school,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'School / grade (optional)',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) {
            setState(() => _showErrors = true);
            return;
          }
          Navigator.pop(
            context,
            widget.profile.copyWith(
              name: _name.text.trim(),
              school: _school.text.trim(),
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}
