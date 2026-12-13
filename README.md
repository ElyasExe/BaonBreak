# BaonBreak

A school food-expense tracker: log what you buy, see how much of your daily
baon is left, and watch your savings grow.

## Features

- **Login / sign up**: email and password accounts (Firebase Authentication),
  with password reset. Each student's data is private to their account.
- **Baon Survival Meter** (Home): daily budget, spent and remaining, with a
  bar showing how much of today's baon is left.
- **Spending alert**: green while 30% or more is left, yellow under 30%,
  red when the budget is exceeded. A message pops up when you cross into
  yellow or red.
- **Meal-based categories**: Breakfast, Morning snacks, Lunch,
  Afternoon snacks, Drinks, Other.
- **Where did my baon go?** (Insights): spending per category for today,
  the last 7 days or all time, with the biggest category called out.
- **Baon Savings Challenge** (Insights, plus a progress tile on Home): set a
  goal, then tap **Add savings** whenever you set money aside. Quick picks
  (₱10/₱20/₱50 and today's leftover baon) and an optional note. Shows goal
  progress, recent savings (removable), today's leftover and your
  under-budget streak.
- **History**: purchases grouped by day with each day's total. Tap to view or
  edit, swipe left or long-press to delete.
- **Profile dashboard**: name, school, stats (total spent, total saved,
  days tracked, average per day, top category, streak), daily budget and
  savings goal, dark mode, sign out.

## Setup

Connect a Firebase project first: see [FIREBASE_SETUP.md](FIREBASE_SETUP.md).
Until then the app shows a "Firebase is not set up yet" screen.

```powershell
flutter pub get
flutter run -d chrome          # web
flutter build apk --release    # Android
flutter test
```

### Demo mode (no Firebase)

Runs the full app with sample data in memory (resets on reload):

```powershell
flutter run -d chrome -t test/demo_main.dart
```

Log in with `juan@school.ph` / `secret123`. `run_demo_web.bat` does the same
at http://localhost:8091.

## How savings are counted

Savings are the amounts you add with **Add savings**; the goal tracks their
total. Unspent baon is only a suggestion (the "Today's leftover" quick pick),
so nothing is counted twice. The under-budget streak counts past school days
(days with at least one purchase) that stayed within your daily budget.

## Code layout

- `lib/main.dart`: app, sign-in gate and the five-tab shell
- `lib/data/backend.dart`: `AuthService` / `UserDataRepository` interfaces
- `lib/data/firebase_backend.dart`: Firebase Auth + Realtime Database implementation
- `lib/logic/baon_math.dart`: alert levels, savings, breakdown (pure functions)
- `lib/models/`: `FoodExpense`, `MealCategory`, `UserProfile`
- `lib/screens/`, `lib/widgets/`, `lib/theme/`: UI
- `database.rules.json`: database security rules
- `test/`: unit and widget tests, the in-memory fake backend, demo entry point
