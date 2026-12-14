import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/meal_category.dart';
import 'package:flutter_application_1/models/savings_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';

Future<void> pumpApp(WidgetTester tester, FakeAuthService auth) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(BaonBreakApp(auth: auth, prefs: prefs));
  await tester.pumpAndSettle();
}

/// Scrolls the visible list until [finder] is built (lists build lazily).
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await reveal(tester, find.text(text));
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> addPurchase(
  WidgetTester tester,
  String name,
  String amount,
  String category,
) async {
  await tapText(tester, 'Add');
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), amount);
  await tester.tap(find.byType(DropdownButtonFormField<MealCategory>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(category).last);
  await tester.pumpAndSettle();
  await tapText(tester, 'Save expense');
}

void main() {
  group('Login and sign up', () {
    testWidgets('Sign up validates, creates the account and opens Home', (
      tester,
    ) async {
      final auth = FakeAuthService();
      await pumpApp(tester, auth);
      expect(find.text('Log in'), findsOneWidget);

      await tapText(tester, 'New here? Create an account');
      await tapText(tester, 'Create account');
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Ana Santos',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'ana@school.ph',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'abc',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'abd',
      );
      await tapText(tester, 'Create account');
      expect(find.text('Use at least 6 characters.'), findsOneWidget);
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'abc123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'abc123',
      );
      await tapText(tester, 'Create account');
      expect(find.text('Hi, Ana!'), findsOneWidget);
      expect(find.text('BAON SURVIVAL METER'), findsOneWidget);
    });

    testWidgets('Log in shows errors, then signs in; sign out returns', (
      tester,
    ) async {
      final auth = FakeAuthService()..seedSignedIn();
      await auth.signOut();
      await pumpApp(tester, auth);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'juan@school.ph',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'wrong!',
      );
      await tapText(tester, 'Log in');
      expect(find.text('Wrong email or password.'), findsOneWidget);

      await tapText(tester, 'Forgot password?');
      expect(auth.resetEmails, ['juan@school.ph']);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tapText(tester, 'Log in');
      expect(find.text('Hi, Juan!'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5)); // let snackbars expire
      await tester.pumpAndSettle();

      await tapText(tester, 'Profile');
      await tapText(tester, 'Sign out');
      await tapText(tester, 'Sign out'); // confirm in the dialog
      expect(
        find.text('Welcome back! Log in to see your baon.'),
        findsOneWidget,
      );
    });
  });

  group('Baon features', () {
    testWidgets('Survival meter turns yellow then red, with alerts', (
      tester,
    ) async {
      final auth = FakeAuthService()..seedSignedIn();
      await pumpApp(tester, auth);
      expect(find.text('Plenty of baon left. Nice pacing!'), findsOneWidget);
      expect(find.text('100% of your baon left'), findsOneWidget);

      await addPurchase(tester, 'Chicken rice meal', '110', 'Lunch');
      expect(
        find.text('Heads up: less than 30% of today\'s baon is left.'),
        findsOneWidget,
      );
      expect(
        find.text('Less than 30% left. Go easy on snacks.'),
        findsOneWidget,
      );

      await addPurchase(tester, 'Siomai', '60', 'Afternoon snacks');
      expect(
        find.text('Budget exceeded! You are over today\'s baon.'),
        findsOneWidget,
      );
      expect(find.text('Budget exceeded by ₱20.00.'), findsOneWidget);
      expect(find.text('-₱20.00'), findsOneWidget);
    });

    testWidgets('Add validates; edit and delete a purchase', (tester) async {
      final auth = FakeAuthService();
      final repo = auth.seedSignedIn();
      await pumpApp(tester, auth);

      await tapText(tester, 'Add');
      await tapText(tester, 'Save expense');
      expect(find.text('Please enter the food or drink name.'), findsOneWidget);
      expect(find.text('Choose a meal category.'), findsOneWidget);
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

      // Fixing a field clears its error right away.
      await tester.enterText(find.byType(TextFormField).first, 'Banana');
      await tester.pump();
      expect(find.text('Please enter the food or drink name.'), findsNothing);
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

      await addPurchase(tester, 'Banana', '15', 'Morning snacks');
      expect(repo.expenses.single.mealCategory, MealCategory.morningSnacks);
      expect(find.text('Banana'), findsOneWidget);

      await tapText(tester, 'History');
      await tapText(tester, 'Banana');
      expect(find.text('Purchase details'), findsOneWidget);
      await tapText(tester, 'Edit purchase');
      await tester.enterText(find.byType(TextFormField).first, 'Banana cue');
      await tapText(tester, 'Save expense');
      expect(repo.expenses.single.foodName, 'Banana cue');
      expect(find.text('Banana cue'), findsOneWidget);

      await tester.longPress(find.text('Banana cue'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Delete');
      expect(repo.expenses, isEmpty);
      expect(find.text('No purchases yet'), findsOneWidget);
    });

    testWidgets('Insights: breakdown by period and savings challenge', (
      tester,
    ) async {
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1, 12);
      final auth = FakeAuthService()
        ..seedSignedIn(
          savingsGoal: 300,
          expenses: [
            purchase('Lugaw', 30, MealCategory.breakfast, today),
            purchase('Iced tea', 25, MealCategory.drinks, today),
            purchase('Chicken rice meal', 90, MealCategory.lunch, yesterday),
          ],
        );
      await pumpApp(tester, auth);
      await tapText(tester, 'Insights');

      expect(find.text('WHERE DID MY BAON GO?'), findsOneWidget);
      expect(find.text('₱145.00'), findsOneWidget); // this week
      expect(
        find.textContaining('Lunch takes the biggest share: 62%'),
        findsOneWidget,
      );

      await tapText(tester, 'Today');
      expect(find.text('₱55.00'), findsOneWidget);
      expect(
        find.textContaining('Breakfast takes the biggest share'),
        findsOneWidget,
      );

      // Nothing set aside yet.
      expect(find.text('₱0.00'), findsOneWidget);
      expect(find.text('saved of your ₱300 goal'), findsOneWidget);
      expect(find.text('Today: ₱95 baon left to save'), findsOneWidget);
      expect(find.text('1 day under budget'), findsOneWidget);
      expect(find.textContaining('Nothing saved yet.'), findsOneWidget);
    });

    testWidgets('Add savings: validates, quick picks, goal, remove', (
      tester,
    ) async {
      final today = DateTime.now();
      final auth = FakeAuthService();
      final repo = auth.seedSignedIn(
        savingsGoal: 100,
        expenses: [purchase('Lugaw', 30, MealCategory.breakfast, today)],
        savings: [
          SavingsEntry(
            amount: 50,
            date: today.subtract(const Duration(days: 1)),
            note: 'Leftover baon',
          ),
        ],
      );
      await pumpApp(tester, auth);

      // Home tile shows progress and opens the sheet.
      expect(find.text('Savings: ₱50 of ₱100'), findsOneWidget);
      await tester.tap(find.byTooltip('Add savings'));
      await tester.pumpAndSettle();
      expect(find.text('How much baon did you set aside?'), findsOneWidget);

      await tapText(tester, 'Save to my savings');
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('savingsAmountField')),
        '1.234',
      );
      await tapText(tester, 'Save to my savings');
      expect(find.text('Use at most 2 decimal places.'), findsOneWidget);

      // Quick pick: today's leftover is 150 - 30 = 120.
      await tapText(tester, "Today's leftover ₱120.00");
      await tapText(tester, 'Save to my savings');
      expect(repo.savings.length, 2);
      expect(repo.savings.last.amount, 120);
      expect(repo.savings.last.note, 'Leftover baon');
      expect(find.textContaining('Goal reached!'), findsOneWidget);
      expect(find.text('Savings: ₱170 of ₱100'), findsOneWidget);

      // Insights lists entries; removing one asks first.
      await tapText(tester, 'Insights');
      await reveal(tester, find.text('Recent savings'));
      expect(find.text('₱170.00'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove savings').first);
      await tester.pumpAndSettle();
      expect(find.text('Remove savings?'), findsOneWidget);
      await tapText(tester, 'Remove');
      expect(repo.savings.single.amount, 50);
      expect(find.text('₱50.00'), findsOneWidget);
      expect(find.text('₱50 to go'), findsOneWidget);
    });

    testWidgets('History groups by day, swipe delete and empty state', (
      tester,
    ) async {
      final auth = FakeAuthService()
        ..seedSignedIn(
          expenses: [
            purchase('Iced tea', 25, MealCategory.drinks),
            purchase('Chicken rice meal', 55, MealCategory.lunch),
          ],
        );
      await pumpApp(tester, auth);
      await tapText(tester, 'History');

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('₱80.00 spent'), findsOneWidget);

      for (final name in ['Iced tea', 'Chicken rice meal']) {
        await tester.drag(find.text(name).last, const Offset(-650, 0));
        await tester.pumpAndSettle();
        expect(find.text('Delete purchase?'), findsOneWidget);
        await tapText(tester, 'Delete');
      }
      expect(find.text('No purchases yet'), findsOneWidget);
    });
  });

  group('Profile dashboard', () {
    testWidgets('Shows stats, edits profile, budget, goal and dark mode', (
      tester,
    ) async {
      final today = DateTime.now();
      final auth = FakeAuthService();
      final repo = auth.seedSignedIn(
        expenses: [
          purchase('Lugaw', 30, MealCategory.breakfast, today),
          purchase(
            'Rice meal',
            70,
            MealCategory.lunch,
            DateTime(today.year, today.month, today.day - 1, 12),
          ),
        ],
        savings: [SavingsEntry(amount: 80, date: today)],
      );
      await pumpApp(tester, auth);
      await tapText(tester, 'Profile');

      expect(find.text('Juan Dela Cruz'), findsOneWidget);
      expect(find.text('juan@school.ph'), findsOneWidget);
      expect(find.text('JC'), findsWidgets);
      expect(find.text('₱100'), findsOneWidget); // total spent
      expect(find.text('₱80'), findsOneWidget); // total saved
      expect(find.text('₱50'), findsOneWidget); // average per day
      expect(find.text('Lunch'), findsOneWidget); // top category

      await tester.tap(find.byTooltip('Edit profile'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'School / grade (optional)'),
        'Rizal High School, Grade 10',
      );
      await tapText(tester, 'Save');
      expect(repo.profile.school, 'Rizal High School, Grade 10');
      expect(find.text('Rizal High School, Grade 10'), findsOneWidget);

      await reveal(tester, find.byKey(const Key('dailyBudgetField')));
      await tester.enterText(find.byKey(const Key('dailyBudgetField')), '0');
      await tapText(tester, 'Save changes');
      expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('dailyBudgetField')), '200');
      await tester.enterText(find.byKey(const Key('savingsGoalField')), '1000');
      await tapText(tester, 'Save changes');
      expect(repo.profile.dailyBudget, 200);
      expect(repo.profile.savingsGoal, 1000);

      final toggle = find.byType(SwitchListTile);
      await reveal(tester, toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(toggle)).brightness, Brightness.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('dark_mode'), isTrue);
    });

    testWidgets('Shows an error with retry when data cannot load', (
      tester,
    ) async {
      final auth = FakeAuthService();
      final repo = auth.seedSignedIn()..denyReads = true;
      await pumpApp(tester, auth);
      expect(find.text('Could not load your baon data'), findsOneWidget);

      repo.denyReads = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load your baon data'), findsNothing);
      expect(find.text('BAON SURVIVAL METER'), findsOneWidget);
    });
  });
}
