// lib/intro_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({Key? key}) : super(key: key);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  @override
  void initState() {
    super.initState();
    // 2초 후 홈 화면으로 이동
    Timer(const Duration(seconds: 2), _checkLoginAndNavigate);
  }

  Future<void> _checkLoginAndNavigate() async {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    const Color mainRed = Color(0xFFFF1574); // 메인 포인트 붉은색

    return Scaffold(
      backgroundColor: Colors.white, // ✅ 전체 배경 하얀색
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🔹 앱 아이콘 (붉은색 포인트)
              Container(
                width: 120,
                height: 120,
               
                child: Center(
                  child: Image.asset(
                    'assets/icon.png', // ← 실제 아이콘 경로로 수정
                    width: 90,
                    height: 90,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // 🔹 메인 타이틀 (붉은색)
              Text(
                '힐링하트',
                style: const TextStyle(
                  color: mainRed, // 🔴 제목도 붉은색
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              // 🔹 서브 텍스트 (진한 회색)
              const Text(
                '전문가의 손길로 힐링하세요',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
