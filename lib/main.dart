import 'package:flutter/material.dart';

import 'data/sqflite_init.dart';
import 'presentation/home_page.dart';
import 'presentation/login_page.dart';
import 'presentation/register_page.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSqflite();
  await AuthService().restore();
  runApp(const MyApp());
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Navy-emerald premium theme (light)
    const navy = Color(0xFF0B1220);
    const emerald = Color(0xFF0FAE7C);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.light,
    ).copyWith(
      primary: emerald,
      secondary: const Color(0xFF2DD4BF), // teal-ish accent
      surface: const Color(0xFFF6F8FB),
      onSurface: const Color(0xFF0F172A),
      background: const Color(0xFFF6F8FB),
      onBackground: const Color(0xFF0F172A),
      tertiary: const Color(0xFF155E75),
    );

    return MaterialApp(
      title: 'Catatku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: colorScheme.onSurface,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 0.5,
          margin: const EdgeInsets.all(10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: colorScheme.surface,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(14),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: emerald, width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          prefixIconColor: MaterialStateColor.resolveWith(
            (states) => states.contains(MaterialState.focused) ? emerald : navy,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
            side: BorderSide(color: const Color(0xFFE2E8F0)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        textTheme: ThemeData.light().textTheme.copyWith(
              titleMedium: ThemeData.light().textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
              bodyMedium: ThemeData.light().textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF334155),
                  ),
              labelSmall: ThemeData.light().textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
            ),
      ),
      initialRoute: AuthService.loggedIn.value ? '/home' : '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
      },

    );
  }
}








