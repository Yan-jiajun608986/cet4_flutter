import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Cet4App());
}

class Cet4App extends StatelessWidget {
  const Cet4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '四级背单词',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'PingFang SC, Microsoft YaHei, sans-serif',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4f46e5)),
      ),
      home: const SplashScreen(),
    );
  }
}
