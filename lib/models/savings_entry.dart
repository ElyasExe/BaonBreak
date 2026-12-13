/// Money a student set aside toward their savings goal.
class SavingsEntry {
  const SavingsEntry({
    this.id = '',
    required this.amount,
    required this.date,
    this.note = '',
  });

  /// Empty for an entry that has not been saved yet.
  final String id;
  final double amount;
  final DateTime date;

  /// Optional, e.g. "Leftover from lunch".
  final String note;

  Map<String, Object> toMap() => {
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory SavingsEntry.fromMap(String id, Map<String, dynamic> map) =>
      SavingsEntry(
        id: id,
        amount: ((map['amount'] as num?) ?? 0).toDouble(),
        date:
            DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
        note: (map['note'] as String?) ?? '',
      );
}
