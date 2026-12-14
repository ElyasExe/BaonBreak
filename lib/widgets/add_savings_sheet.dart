import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../models/savings_entry.dart';

/// Opens the "Add savings" sheet. Returns the new entry, or null if the
/// student closed it. [todayLeft] is today's unspent baon, offered as a
/// one-tap amount.
Future<SavingsEntry?> showAddSavingsSheet(
  BuildContext context, {
  required double todayLeft,
}) => showModalBottomSheet<SavingsEntry>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _AddSavingsSheet(todayLeft: todayLeft),
);

class _AddSavingsSheet extends StatefulWidget {
  const _AddSavingsSheet({required this.todayLeft});

  final double todayLeft;

  @override
  State<_AddSavingsSheet> createState() => _AddSavingsSheetState();
}

class _AddSavingsSheetState extends State<_AddSavingsSheet> {
  final _formKey = GlobalKey<FormState>();

  /// After a failed save, re-check fields as the user fixes them.
  bool _showErrors = false;
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _pick(double value, [String note = '']) {
    _amount.text = value.toStringAsFixed(
      value == value.roundToDouble() ? 0 : 2,
    );
    if (note.isNotEmpty && _note.text.isEmpty) _note.text = note;
    _formKey.currentState?.validate();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.pop(
      context,
      SavingsEntry(
        amount: parseAmount(_amount.text)!,
        date: DateTime.now(),
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final leftover = widget.todayLeft;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: _showErrors
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add savings',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'How much baon did you set aside?',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('savingsAmountField'),
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₱ ',
                prefixIcon: Icon(Icons.savings_outlined),
              ),
              validator: validateAmount,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final value in const [10.0, 20.0, 50.0])
                  ActionChip(
                    label: Text(peso(value, 0)),
                    onPressed: () => _pick(value),
                  ),
                if (leftover > 0)
                  ActionChip(
                    avatar: const Icon(Icons.today_outlined, size: 18),
                    label: Text('Today\'s leftover ${peso(leftover)}'),
                    onPressed: () => _pick(leftover, 'Leftover baon'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Skipped the afternoon snack',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.add),
              label: const Text('Save to my savings'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
