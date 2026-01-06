import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const BrewViewApp());
}

class BrewViewApp extends StatelessWidget {
  const BrewViewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrewView',
      theme: ThemeData(
        primaryColor: const Color(0xFF6F4E37),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.brown,
        ).copyWith(
          secondary: const Color(0xFFD4A55D),
        ),
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}