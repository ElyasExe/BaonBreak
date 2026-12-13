/// Pesos with thousands separators and the minus sign in front:
/// ₱1,250.00 and -₱20.00 (not ₱-20.00).
String peso(double value, [int digits = 2]) {
  final fixed = value.abs().toStringAsFixed(digits);
  final dot = fixed.indexOf('.');
  final whole = dot < 0 ? fixed : fixed.substring(0, dot);
  final fraction = dot < 0 ? '' : fixed.substring(dot);
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${value < 0 && double.parse(fixed) != 0 ? '-' : ''}₱$grouped$fraction';
}

/// Reads an amount typed by the user. Accepts "1,250.50" and "₱ 20".
double? parseAmount(String? text) {
  final cleaned = (text ?? '').replaceAll(RegExp(r'[₱,\s]'), '');
  final value = double.tryParse(cleaned);
  return value == null || !value.isFinite ? null : value;
}

/// Shared validator for money fields.
String? validateAmount(String? text, {double max = 1000000}) {
  final value = parseAmount(text);
  if (value == null || value <= 0) return 'Enter an amount greater than zero.';
  if (value > max) return 'That amount is too large.';
  final cleaned = (text ?? '').replaceAll(RegExp(r'[₱,\s]'), '');
  if (!RegExp(r'^\d*(\.\d{0,2})?$').hasMatch(cleaned)) {
    return 'Use at most 2 decimal places.';
  }
  return null;
}
