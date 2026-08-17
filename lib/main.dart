import 'package:flutter/material.dart';
import 'features/lsa_verification/presentation/lsa_verification_screen.dart';

void main() {
  runApp(const HabotConnectApp());
}

class HabotConnectApp extends StatelessWidget {
  const HabotConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabotConnect LSA Verification',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        fontFamily: 'Roboto',
      ),
      home: const LsaVerificationScreen(),
    );
  }
}
