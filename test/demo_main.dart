// Runs BaonBreak with an in-memory backend and sample data, no Firebase
// needed. Data resets on reload. Handy for demos and UI checks:
//   flutter run -d chrome -t test/demo_main.dart
// Demo login: juan@school.ph / secret123

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/meal_category.dart';
import 'package:flutter_application_1/models/savings_entry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.now();
  DateTime daysAgo(int days, int hour) =>
      DateTime(now.year, now.month, now.day - days, hour);

  final auth = FakeAuthService()
    ..seedSignedIn(
      expenses: [
        purchase(
          'Pandesal and coffee',
          35,
          MealCategory.breakfast,
          daysAgo(0, 7),
        ),
        purchase('Banana cue', 15, MealCategory.morningSnacks, daysAgo(0, 10)),
        purchase('Chicken adobo meal', 60, MealCategory.lunch, daysAgo(0, 12)),
        purchase('Lugaw', 30, MealCategory.breakfast, daysAgo(1, 7)),
        purchase('Pork sisig rice', 65, MealCategory.lunch, daysAgo(1, 12)),
        purchase('Iced tea', 20, MealCategory.drinks, daysAgo(1, 15)),
        purchase('Siomai rice', 55, MealCategory.lunch, daysAgo(2, 12)),
        purchase('Turon', 15, MealCategory.afternoonSnacks, daysAgo(2, 15)),
        purchase('Spaghetti', 50, MealCategory.lunch, daysAgo(3, 12)),
        purchase('Milk tea', 75, MealCategory.drinks, daysAgo(3, 16)),
        purchase('Fishball', 20, MealCategory.afternoonSnacks, daysAgo(3, 15)),
      ],
      savings: [
        SavingsEntry(amount: 40, date: daysAgo(3, 17), note: 'Leftover baon'),
        SavingsEntry(amount: 35, date: daysAgo(2, 17), note: 'Leftover baon'),
        SavingsEntry(
          amount: 20,
          date: daysAgo(1, 17),
          note: 'Skipped milk tea',
        ),
      ],
    );
  await auth.signOut(); // start on the login screen
  runApp(
    BaonBreakApp(auth: auth, prefs: await SharedPreferences.getInstance()),
  );
}
