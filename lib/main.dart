
import 'package:flutter/material.dart';
import 'screens/categories_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe App',

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Georgia',

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B50),
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: const Color(0xFFF5F7F2),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF356B50),
          foregroundColor: Colors.white,
          elevation: 3,
          centerTitle: true,
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shadowColor: Color(0x40356B50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),

      home: const CategoriesScreen(),
    );
  }
}
