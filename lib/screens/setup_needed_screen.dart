import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';

/// Shown instead of the app while lib/firebase_options.dart still has
/// placeholder values, so a missing setup is obvious rather than a crash.
class SetupNeededApp extends StatelessWidget {
  const SetupNeededApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BaonBreak',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 96),
                const SizedBox(height: 16),
                Text(
                  'Firebase is not set up yet',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'BaonBreak needs a Firebase project for accounts. Follow '
                  'FIREBASE_SETUP.md, put your values in '
                  'lib/firebase_options.dart, then restart the app.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
