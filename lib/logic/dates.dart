import 'package:material_ui/material_ui.dart';

import 'baon_math.dart';

/// "Today", "Yesterday", "Dec 11", or "Dec 11, 2025" for another year.
String friendlyDate(BuildContext context, DateTime date, {DateTime? now}) {
  final today = dayOf(now ?? DateTime.now());
  final day = dayOf(date);
  if (day == today) return 'Today';
  if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
  final local = MaterialLocalizations.of(context);
  return day.year == today.year
      ? local.formatShortMonthDay(day)
      : local.formatShortDate(day);
}
