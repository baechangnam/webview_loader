import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'intro_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});  // ← super.key 꼭 넣어주기

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '힐링하트',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ko', 'KR'),
      ],
      initialRoute: '/intro',
      routes: {
        '/intro': (_) => const IntroScreen(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}
