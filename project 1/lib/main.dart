import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/auth_service.dart';
import 'core/services/workout_service.dart';
import 'core/services/streak_service.dart';
import 'core/services/battle_service.dart';
import 'core/ai/workout_concierge.dart';
import 'core/providers/app_state.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/workout_screen.dart';
import 'ui/screens/workout_list_screen.dart';
import 'ui/screens/battle_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/concierge_screen.dart';
import 'ui/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService();
  final workoutService = WorkoutService();
  final streakService = StreakService();
  final battleService = BattleService();
  final concierge = WorkoutConcierge();

  final appState = AppState(
    authService: authService,
    workoutService: workoutService,
    streakService: streakService,
    battleService: battleService,
    concierge: concierge,
  );

  await appState.initialize();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF4CAF50),
          secondary: const Color(0xFFFF6B6B),
          surface: const Color(0xFF16213e),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF16213e),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF16213e),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/workout': (context) => const WorkoutScreen(),
        '/workout_list': (context) => const WorkoutListScreen(),
        '/battle': (context) => const BattleScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/concierge': (context) => const ConciergeScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
