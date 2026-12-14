import 'package:material_ui/material_ui.dart';

import '../logic/money.dart';
import '../models/food_expense.dart';
import '../models/meal_category.dart';

class AddExpenseScreen extends StatefulWidget {
  final ValueChanged<FoodExpense> onSave;

  final FoodExpense? initialExpense;

  const AddExpenseScreen({
    super.key,
    required this.onSave,
    this.initialExpense,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  /// After a failed save, re-check fields as the user fixes them.
  bool _showErrors = false;
  late final TextEditingController _foodController;
  late final TextEditingController _amountController;
  MealCategory? _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final expense = widget.initialExpense;
    _foodController = TextEditingController(text: expense?.foodName);
    _amountController = TextEditingController(
      text: expense?.amount.toStringAsFixed(2),
    );
    _category = expense?.mealCategory;
    _date = expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _foodController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      // A purchase can't happen in the future.
      lastDate: DateTime.now(),
    );
    if (mounted && picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _showErrors = true);
      return;
    }
    final expense = FoodExpense(
      id: widget.initialExpense?.id ?? '',
      foodName: _foodController.text.trim(),
      amount: parseAmount(_amountController.text)!,
      mealCategory: _category!,
      date: _date,
    );
    widget.onSave(expense);
    if (widget.initialExpense == null) {
      _formKey.currentState!.reset();
      _foodController.clear();
      _amountController.clear();
      setState(() {
        _showErrors = false;
        _category = null;
        _date = DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (widget.initialExpense == null) ...[
          Text(
            'Add expense',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Log what you bought so your survival meter stays accurate.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
        ],
        Form(
          key: _formKey,
          autovalidateMode: _showErrors
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel('What did you buy?'),
              TextFormField(
                controller: _foodController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'e.g. Chicken rice meal',
                  prefixIcon: Icon(Icons.fastfood_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter the food or drink name.'
                    : null,
              ),
              const SizedBox(height: 18),
              const _FieldLabel('How much did it cost?'),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '₱ ',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: validateAmount,
              ),
              const SizedBox(height: 20),
              const _FieldLabel('Meal category'),
              DropdownButtonFormField<MealCategory>(
                initialValue: widget.initialExpense?.mealCategory,
                decoration: const InputDecoration(
                  hintText: 'Choose a category',
                  prefixIcon: Icon(Icons.restaurant_menu_outlined),
                ),
                items: [
                  for (final category in MealCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                ],
                onChanged: (value) => _category = value,
                validator: (value) =>
                    value == null ? 'Choose a meal category.' : null,
              ),
              const SizedBox(height: 18),
              const _FieldLabel('Purchase date'),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  '${MaterialLocalizations.of(context).formatMediumDate(_date)}'
                  '  •  Change date',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Save expense'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
