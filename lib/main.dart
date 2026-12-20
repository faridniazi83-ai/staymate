import 'package:flutter/material.dart';

import 'screens/my_bookings_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StayMateApp());
}

class StayMateApp extends StatelessWidget {
  const StayMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StayMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
      routes: {
        '/my-bookings': (context) => const MyBookingsScreen(),
      },
    );
  }
}
