import 'package:flutter/material.dart';
import 'widgets/bottom_navigation.dart';

void main() {
  runApp(const WorkTimeApp());
}

class WorkTimeApp extends StatelessWidget {
  const WorkTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WorkTime',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF397A65),
          primary: const Color(0xFF397A65),
        ),
        fontFamily: 'Roboto',
      ),
      home: const BottomNavigation(),
    );
  }
}