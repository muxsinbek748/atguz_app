import 'package:material_ui/material_ui.dart';

import 'core/app_state.dart';
import 'core/season.dart';
import 'core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.load();
  runApp(const AtgApp());
}

class AtgApp extends StatelessWidget {
  const AtgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StateBuilder(
      builder: (context, state) {
        return MaterialApp(
          title: 'ATG — AI Test Generator',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(false),
          darkTheme: buildTheme(true),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: state.isLoggedIn ? const HomeScreen() : const AuthScreen(),
          // Mavsum foni va uchqunlari barcha sahifalarda ko'rinadi.
          builder: (context, child) {
            return Stack(
              children: [
                Positioned.fill(
                  child: SeasonBackground(
                    season: state.season,
                    dark: state.darkMode,
                  ),
                ),
                ?child,
                Positioned.fill(
                  child: SeasonParticles(
                    season: state.season,
                    dark: state.darkMode,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
