import 'package:flutter/material.dart';
import 'package:e_calc/screens/calculator_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'كاسيو fx-991',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1E2C3A),
        scaffoldBackgroundColor: const Color(0xFF1E2C3A),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}