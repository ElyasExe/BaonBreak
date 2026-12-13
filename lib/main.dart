import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/backend.dart';
import 'data/firebase_backend.dart';
import 'firebase_options.dart';
import 'logic/baon_math.dart';
import 'logic/money.dart';
import 'models/food_expense.dart';
import 'models/savings_entry.dart';
import 'models/user_profile.dart';
import 'screens/add_expense_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/expense_detail_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/setup_needed_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/add_savings_sheet.dart';
import 'widgets/app_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!DefaultFirebaseOptions.isConfigured) {
    runApp(const SetupNeededApp());
    return;
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  runApp(BaonBreakApp(auth: FirebaseAuthService(), prefs: prefs));
}

class BaonBreakApp extends StatefulWidget {
  const BaonBreakApp({super.key, required this.auth, required this.prefs});

  final AuthService auth;

  /// Device settings (dark mode). Purchases live in the account, not here.
  final SharedPreferences prefs;

  @override
  State<BaonBreakApp> createState() => _BaonBreakAppState();
}

class _BaonBreakAppState extends State<BaonBreakApp> {
  static const _darkKey = 'dark_mode';
  late bool _dark = widget.prefs.getBool(_darkKey) ?? false;

  // Created once: a new stream on every build would make StreamBuilder start
  // over (flash the loading screen) whenever the app rebuilds.
  late final Stream<AppUser?> _authState = widget.auth.authStateChanges();

  void _setDark(bool value) {
    setState(() => _dark = value);
    widget.prefs.setBool(_darkKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BaonBreak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: StreamBuilder<AppUser?>(
        stream: _authState,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _Loading();
          }
          final user = snapshot.data;
          if (user == null) return AuthScreen(auth: widget.auth);
          return BaonBreakShell(
            key: ValueKey(user.uid),
            repository: widget.auth.repositoryFor(user),
            onSignOut: widget.auth.signOut,
            dark: _dark,
            onThemeChanged: _setDark,
          );
        },
      ),
      onGenerateRoute: (settings) {
        final expense = settings.arguments;
        if (settings.name == ExpenseDetailScreen.routeName &&
            expense is FoodExpense) {
          return MaterialPageRoute<FoodExpense>(
            settings: settings,
            builder: (_) => ExpenseDetailScreen(expense: expense),
          );
        }
        return null;
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppLogo(size: 140),
          SizedBox(height: 24),
          CircularProgressIndicator(semanticsLabel: 'Loading'),
        ],
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry, required this.onSignOut});

  final VoidCallback onRetry;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 16),
            Text(
              'Could not load your baon data',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Check your internet connection and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
            TextButton(onPressed: onSignOut, child: const Text('Sign out')),
          ],
        ),
      ),
    ),
  );
}

/// The signed-in app: five tabs over one user's profile and purchases.
class BaonBreakShell extends StatefulWidget {
  const BaonBreakShell({
    super.key,
    required this.repository,
    required this.onSignOut,
    required this.dark,
    required this.onThemeChanged,
  });

  final UserDataRepository repository;
  final Future<void> Function() onSignOut;
  final bool dark;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<BaonBreakShell> createState() => _BaonBreakShellState();
}

class _BaonBreakShellState extends State<BaonBreakShell> {
  int _selectedIndex = 0;
  UserProfile? _profile;
  List<FoodExpense>? _expenses;
  List<SavingsEntry>? _savings;
  bool _loadFailed = false;
  StreamSubscription<UserProfile>? _profileSub;
  StreamSubscription<List<FoodExpense>>? _expensesSub;
  StreamSubscription<List<SavingsEntry>>? _savingsSub;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  /// Listens to the account's data. If the server refuses (for example the
  /// database rules are not published yet), shows an error instead of an
  /// endless spinner.
  void _subscribe() {
    _profileSub?.cancel();
    _expensesSub?.cancel();
    _savingsSub?.cancel();
    void failed(Object _) {
      if (mounted) setState(() => _loadFailed = true);
    }

    _profileSub = widget.repository.watchProfile().listen(
      (profile) => setState(() => _profile = profile),
      onError: failed,
    );
    _expensesSub = widget.repository.watchExpenses().listen(
      (expenses) => setState(() => _expenses = expenses),
      onError: failed,
    );
    _savingsSub = widget.repository.watchSavings().listen(
      (savings) => setState(() => _savings = savings),
      onError: failed,
    );
  }

  void _retry() {
    setState(() => _loadFailed = false);
    _subscribe();
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _expensesSub?.cancel();
    _savingsSub?.cancel();
    super.dispose();
  }

  List<FoodExpense> get _list => _expenses ?? const [];

  double get _todaySpent => spentOn(_list, DateTime.now());

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Writes go to Firebase in the background: with no internet they are
  /// queued and synced later, so the app does not wait for them.
  void _write(Future<void> future) {
    future.catchError((Object _) {
      if (mounted) _notify('Could not save to your account. Try again.');
    });
  }

  Future<void> _openExpense(FoodExpense expense) async {
    final updated = await Navigator.pushNamed<FoodExpense>(
      context,
      ExpenseDetailScreen.routeName,
      arguments: expense,
    );
    if (!mounted || updated == null) return;
    _write(widget.repository.saveExpense(updated));
    _notify('Purchase updated.');
  }

  void _addExpense(FoodExpense expense) {
    final budget = _profile!.dailyBudget;
    final before = budgetStatus(budget, _todaySpent);
    final after = expense.occursOn(DateTime.now())
        ? budgetStatus(budget, _todaySpent + expense.amount)
        : before;
    _write(widget.repository.saveExpense(expense));
    setState(() => _selectedIndex = 0);
    if (after != before && after == BudgetStatus.exceeded) {
      _notify('Budget exceeded! You are over today\'s baon.');
    } else if (after != before && after == BudgetStatus.low) {
      _notify('Heads up: less than 30% of today\'s baon is left.');
    } else {
      _notify('Food expense added!');
    }
  }

  void _deleteExpense(String id) {
    _write(widget.repository.deleteExpense(id));
    _notify('Purchase deleted.');
  }

  Future<void> _addSavings() async {
    final entry = await showAddSavingsSheet(
      context,
      todayLeft: _profile!.dailyBudget - _todaySpent,
    );
    if (!mounted || entry == null) return;
    final goal = _profile!.savingsGoal;
    final before = totalSavings(_savings ?? const []);
    _write(widget.repository.addSavings(entry));
    if (before < goal && before + entry.amount >= goal) {
      _notify('Goal reached! You saved ${peso(before + entry.amount)}. 🎉');
    } else {
      _notify('Added ${peso(entry.amount)} to your savings.');
    }
  }

  void _deleteSavings(SavingsEntry entry) {
    _write(widget.repository.deleteSavings(entry.id));
    _notify('Removed ${peso(entry.amount)} from your savings.');
  }

  void _saveProfile(UserProfile profile) =>
      _write(widget.repository.saveProfile(profile));

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (_loadFailed) {
      return _LoadError(onRetry: _retry, onSignOut: widget.onSignOut);
    }
    final savings = _savings;
    if (profile == null || _expenses == null || savings == null) {
      return const _Loading();
    }

    final screens = [
      HomeScreen(
        profile: profile,
        spent: _todaySpent,
        expenses: _list,
        onOpen: _openExpense,
        heroEnabled: _selectedIndex == 0,
        onAddExpense: () => setState(() => _selectedIndex = 1),
        savings: savings,
        onAddSavings: _addSavings,
        onOpenProfile: () => setState(() => _selectedIndex = 4),
      ),
      AddExpenseScreen(onSave: _addExpense),
      HistoryScreen(
        expenses: _list,
        onDelete: _deleteExpense,
        onOpen: _openExpense,
        active: _selectedIndex == 2,
      ),
      InsightsScreen(
        profile: profile,
        expenses: _list,
        savings: savings,
        onAddSavings: _addSavings,
        onDeleteSavings: _deleteSavings,
      ),
      ProfileScreen(
        profile: profile,
        expenses: _list,
        savings: savings,
        onSave: _saveProfile,
        dark: widget.dark,
        onThemeChanged: widget.onThemeChanged,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
