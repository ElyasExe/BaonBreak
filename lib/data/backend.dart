import '../models/food_expense.dart';
import '../models/savings_entry.dart';
import '../models/user_profile.dart';

/// The signed-in account.
class AppUser {
  const AppUser({required this.uid, required this.email});
  final String uid;
  final String email;
}

/// A sign-in or sign-up problem, with a message that can be shown to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Accounts. The app only talks to this interface, so tests can use a fake.
abstract class AuthService {
  /// The current user, re-emitted whenever someone signs in or out.
  Stream<AppUser?> authStateChanges();

  Future<void> signIn({required String email, required String password});

  /// Creates the account and its profile.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// The data store for one signed-in user.
  UserDataRepository repositoryFor(AppUser user);
}

/// One user's profile, purchases and savings.
abstract class UserDataRepository {
  Stream<UserProfile> watchProfile();
  Future<void> saveProfile(UserProfile profile);

  /// All purchases, newest first.
  Stream<List<FoodExpense>> watchExpenses();

  /// Saves a new purchase (empty id) or replaces an existing one.
  Future<void> saveExpense(FoodExpense expense);
  Future<void> deleteExpense(String id);

  /// Money set aside toward the savings goal, newest first.
  Stream<List<SavingsEntry>> watchSavings();
  Future<void> addSavings(SavingsEntry entry);
  Future<void> deleteSavings(String id);
}
