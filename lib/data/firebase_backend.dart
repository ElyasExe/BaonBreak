import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/food_expense.dart';
import '../models/savings_entry.dart';
import '../models/user_profile.dart';
import 'backend.dart';

/// Firebase Authentication (email + password) and Firebase Realtime Database.
///
/// Database layout (see database.rules.json):
///   users/{uid}/profile          profile and budget settings
///   users/{uid}/expenses/{id}    purchases
///   users/{uid}/savings/{id}     money set aside toward the goal
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseDatabase? database})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = database ?? FirebaseDatabase.instance;

  final FirebaseAuth _auth;
  final FirebaseDatabase _db;

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUser(uid: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () => _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    await _userRef(user.uid)
        .child('profile')
        .set(
          UserProfile(
            name: name.trim(),
            email: email.trim(),
            createdAt: DateTime.now(),
          ).toMap(),
        );
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  UserDataRepository repositoryFor(AppUser user) =>
      _RealtimeRepository(_userRef(user.uid), user.email);

  DatabaseReference _userRef(String uid) => _db.ref('users/$uid');

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    } on FirebaseException catch (e) {
      throw AuthException(e.message ?? 'Something went wrong. Try again.');
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-email' => 'That email address doesn\'t look right.',
    'user-disabled' => 'This account has been disabled.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Wrong email or password.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'Use a stronger password (at least 6 characters).',
    'too-many-requests' => 'Too many tries. Wait a moment and try again.',
    'network-request-failed' => 'No internet connection. Try again.',
    'operation-not-allowed' =>
      'Email sign-in is not turned on in Firebase yet.',
    _ => 'Something went wrong ($code). Try again.',
  };
}

class _RealtimeRepository implements UserDataRepository {
  _RealtimeRepository(this._userRef, this._email);

  final DatabaseReference _userRef;
  final String _email;

  DatabaseReference get _profile => _userRef.child('profile');
  DatabaseReference get _expenses => _userRef.child('expenses');
  DatabaseReference get _savings => _userRef.child('savings');

  /// Realtime Database hands back loosely typed maps; the models want
  /// `Map<String, dynamic>`.
  static Map<String, dynamic>? _asMap(Object? value) => value is Map
      ? {for (final e in value.entries) e.key.toString(): e.value}
      : null;

  @override
  Stream<UserProfile> watchProfile() => _profile.onValue.map((event) {
    final data = _asMap(event.snapshot.value);
    // A missing profile (e.g. sign-up was interrupted) gets defaults.
    if (data == null) return UserProfile(name: '', email: _email);
    return UserProfile.fromMap(data);
  });

  @override
  Future<void> saveProfile(UserProfile profile) =>
      _profile.update(profile.toMap());

  @override
  Stream<List<FoodExpense>> watchExpenses() => _expenses.onValue.map((event) {
    final all = _asMap(event.snapshot.value) ?? const {};
    return [
      for (final entry in all.entries)
        if (_asMap(entry.value) case final map?)
          FoodExpense.fromMap(entry.key, map),
    ]..sort((a, b) => b.date.compareTo(a.date));
  });

  @override
  Future<void> saveExpense(FoodExpense expense) => expense.id.isEmpty
      ? _expenses.push().set(expense.toMap())
      : _expenses.child(expense.id).set(expense.toMap());

  @override
  Future<void> deleteExpense(String id) => _expenses.child(id).remove();

  @override
  Stream<List<SavingsEntry>> watchSavings() => _savings.onValue.map((event) {
    final all = _asMap(event.snapshot.value) ?? const {};
    return [
      for (final entry in all.entries)
        if (_asMap(entry.value) case final map?)
          SavingsEntry.fromMap(entry.key, map),
    ]..sort((a, b) => b.date.compareTo(a.date));
  });

  @override
  Future<void> addSavings(SavingsEntry entry) =>
      _savings.push().set(entry.toMap());

  @override
  Future<void> deleteSavings(String id) => _savings.child(id).remove();
}
