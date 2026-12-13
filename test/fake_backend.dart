import 'dart:async';

import 'package:flutter_application_1/data/backend.dart';
import 'package:flutter_application_1/models/food_expense.dart';
import 'package:flutter_application_1/models/meal_category.dart';
import 'package:flutter_application_1/models/savings_entry.dart';
import 'package:flutter_application_1/models/user_profile.dart';

/// An unsaved purchase (empty id), dated now unless [date] is given.
FoodExpense purchase(
  String name,
  double amount,
  MealCategory category, [
  DateTime? date,
]) => FoodExpense(
  id: '',
  foodName: name,
  amount: amount,
  mealCategory: category,
  date: date ?? DateTime.now(),
);

/// In-memory stand-in for Firebase, with the same behaviour the UI relies on.
class FakeAuthService implements AuthService {
  final _users = <String, ({String password, String uid})>{};
  final repos = <String, FakeRepository>{};
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? current;
  int _nextUid = 1;

  /// Adds an account and signs it in, as if the user had just signed up.
  FakeRepository seedSignedIn({
    String name = 'Juan Dela Cruz',
    String email = 'juan@school.ph',
    String password = 'secret123',
    double dailyBudget = 150,
    double savingsGoal = 500,
    List<FoodExpense> expenses = const [],
    List<SavingsEntry> savings = const [],
  }) {
    final uid = 'u${_nextUid++}';
    _users[email] = (password: password, uid: uid);
    final repo = repos[uid] = FakeRepository(
      UserProfile(
        name: name,
        email: email,
        dailyBudget: dailyBudget,
        savingsGoal: savingsGoal,
        createdAt: DateTime(2026, 12, 1),
      ),
    );
    for (final expense in expenses) {
      repo.saveExpense(expense);
    }
    for (final entry in savings) {
      repo.addSavings(entry);
    }
    current = AppUser(uid: uid, email: email);
    return repo;
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield current;
    yield* _changes.stream;
  }

  void _emit(AppUser? user) {
    current = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final account = _users[email.trim()];
    if (account == null || account.password != password) {
      throw const AuthException('Wrong email or password.');
    }
    _emit(AppUser(uid: account.uid, email: email.trim()));
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_users.containsKey(email.trim())) {
      throw const AuthException('An account with this email already exists.');
    }
    final uid = 'u${_nextUid++}';
    _users[email.trim()] = (password: password, uid: uid);
    repos[uid] = FakeRepository(
      UserProfile(name: name.trim(), email: email.trim()),
    );
    _emit(AppUser(uid: uid, email: email.trim()));
  }

  final resetEmails = <String>[];

  @override
  Future<void> sendPasswordReset(String email) async => resetEmails.add(email);

  @override
  Future<void> signOut() async => _emit(null);

  @override
  UserDataRepository repositoryFor(AppUser user) => repos[user.uid]!;
}

class FakeRepository implements UserDataRepository {
  FakeRepository(this.profile);

  UserProfile profile;
  final expenses = <FoodExpense>[];
  final _profileChanges = StreamController<UserProfile>.broadcast();
  final _expenseChanges = StreamController<List<FoodExpense>>.broadcast();
  final savings = <SavingsEntry>[];
  final _savingsChanges = StreamController<List<SavingsEntry>>.broadcast();
  int _nextId = 1;

  /// When true, reading data fails the way Firebase does when its rules
  /// refuse access.
  bool denyReads = false;

  List<FoodExpense> get _sorted =>
      [...expenses]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<UserProfile> watchProfile() async* {
    if (denyReads) throw StateError('permission-denied');
    yield profile;
    yield* _profileChanges.stream;
  }

  @override
  Future<void> saveProfile(UserProfile updated) async {
    profile = updated;
    _profileChanges.add(updated);
  }

  @override
  Stream<List<FoodExpense>> watchExpenses() async* {
    if (denyReads) throw StateError('permission-denied');
    yield _sorted;
    yield* _expenseChanges.stream;
  }

  @override
  Future<void> saveExpense(FoodExpense expense) async {
    if (expense.id.isEmpty) {
      expenses.add(expense.copyWith(id: 'e${_nextId++}'));
    } else {
      final index = expenses.indexWhere((e) => e.id == expense.id);
      if (index < 0) {
        expenses.add(expense);
      } else {
        expenses[index] = expense;
      }
    }
    _expenseChanges.add(_sorted);
  }

  @override
  Future<void> deleteExpense(String id) async {
    expenses.removeWhere((e) => e.id == id);
    _expenseChanges.add(_sorted);
  }

  List<SavingsEntry> get _sortedSavings =>
      [...savings]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<SavingsEntry>> watchSavings() async* {
    if (denyReads) throw StateError('permission-denied');
    yield _sortedSavings;
    yield* _savingsChanges.stream;
  }

  @override
  Future<void> addSavings(SavingsEntry entry) async {
    savings.add(
      SavingsEntry(
        id: 's${_nextId++}',
        amount: entry.amount,
        date: entry.date,
        note: entry.note,
      ),
    );
    _savingsChanges.add(_sortedSavings);
  }

  @override
  Future<void> deleteSavings(String id) async {
    savings.removeWhere((e) => e.id == id);
    _savingsChanges.add(_sortedSavings);
  }
}
