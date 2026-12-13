/// A signed-in student's profile and budget settings.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.school = '',
    this.dailyBudget = defaultBudget,
    this.savingsGoal = defaultSavingsGoal,
    this.createdAt,
  });

  static const defaultBudget = 150.0;
  static const defaultSavingsGoal = 500.0;

  final String name;
  final String email;
  final String school;
  final double dailyBudget;
  final double savingsGoal;
  final DateTime? createdAt;

  /// Up to two initials for the avatar, e.g. "Juan Dela Cruz" -> "JD".
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? school,
    double? dailyBudget,
    double? savingsGoal,
  }) => UserProfile(
    name: name ?? this.name,
    email: email,
    school: school ?? this.school,
    dailyBudget: dailyBudget ?? this.dailyBudget,
    savingsGoal: savingsGoal ?? this.savingsGoal,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'email': email,
    'school': school,
    'dailyBudget': dailyBudget,
    'savingsGoal': savingsGoal,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
    name: (map['name'] as String?) ?? '',
    email: (map['email'] as String?) ?? '',
    school: (map['school'] as String?) ?? '',
    dailyBudget: ((map['dailyBudget'] as num?) ?? defaultBudget).toDouble(),
    savingsGoal: ((map['savingsGoal'] as num?) ?? defaultSavingsGoal)
        .toDouble(),
    createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? ''),
  );
}
