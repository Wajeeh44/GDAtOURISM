import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/navigation/app_router.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const sage = Color(0xFF9CB080);
    const green = Color(0xFF618764);
    const pine = Color(0xFF2B5748);
    const deep = Color(0xFF273338);

    final lightScheme = const ColorScheme(
      brightness: Brightness.light,
      primary: pine,
      onPrimary: Colors.white,
      secondary: green,
      onSecondary: Colors.white,
      tertiary: sage,
      onTertiary: deep,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: deep,
    );

    final darkScheme = const ColorScheme(
      brightness: Brightness.dark,
      primary: sage,
      onPrimary: deep,
      secondary: green,
      onSecondary: Colors.white,
      tertiary: pine,
      onTertiary: Colors.white,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: deep,
      onSurface: Color(0xFFE6ECE9),
    );

    return MaterialApp.router(
      title: 'TOURISM',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: lightScheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        cardColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: lightScheme.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: lightScheme.primary,
            side: BorderSide(color: lightScheme.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          selectedColor: lightScheme.primary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFD6E0D8)),
          labelStyle: const TextStyle(color: deep),
          secondaryLabelStyle: const TextStyle(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: lightScheme.primary,
          unselectedItemColor: const Color(0xFF6B7A72),
          elevation: 8,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.surface,
          foregroundColor: darkScheme.onSurface,
          elevation: 0,
          centerTitle: false,
        ),
        scaffoldBackgroundColor: const Color(0xFF1F2A2F),
        cardColor: const Color(0xFF2A373C),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkScheme.primary,
            foregroundColor: darkScheme.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: darkScheme.primary,
            side: BorderSide(color: darkScheme.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          selectedColor: darkScheme.primary,
          backgroundColor: const Color(0xFF2A373C),
          side: const BorderSide(color: Color(0xFF3B4A4F)),
          labelStyle: TextStyle(color: darkScheme.onSurface),
          secondaryLabelStyle: TextStyle(color: darkScheme.onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFF273338),
          selectedItemColor: darkScheme.primary,
          unselectedItemColor: const Color(0xFF9BA9A4),
          elevation: 8,
        ),
      ),
      themeMode: ThemeMode.system,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
