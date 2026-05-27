import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'home_screen.dart';
import '../database/database_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _natures = [
    [const Color(0xFFff9a9e), const Color(0xFFfecfef), const Color(0xFFa1c4fd), const Color(0xFFc2e9fb)],
    [const Color(0xFF134e5e), const Color(0xFF71b280), const Color(0xFFe0eec6)],
    [const Color(0xFF2193b0), const Color(0xFF6dd5ed), Colors.white],
    [const Color(0xFF8e9eab), const Color(0xFFeef2f3), const Color(0xFFc9d6ff)],
    [const Color(0xFF0f0c29), const Color(0xFF302b63), const Color(0xFF24243e)],
  ];

  final _featured = [
    ['persist','坚持；持续','/pərˈsɪst/','If you persist, you will succeed.','电影《The Pursuit of Happyness》'],
    ['courage','勇气','/ˈkʌrɪdʒ/','Courage is not the absence of fear.','Nelson Mandela'],
    ['dream','梦想','/driːm/','All our dreams can come true.','Walt Disney'],
    ['hope','希望','/hoʊp/','Hope is a good thing.','电影《Shawshank Redemption》'],
    ['believe','相信','/bɪˈliːv/','Believe you can and you are halfway there.','Theodore Roosevelt'],
  ];

  late int _natureIdx;
  late int _wordIdx;

  @override
  void initState() {
    super.initState();
    _natureIdx = Random().nextInt(_natures.length);
    _wordIdx = Random().nextInt(_featured.length);
    Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = _featured[_wordIdx];
    final n = _natures[_natureIdx];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: n,
          ),
        ),
        child: Stack(
          children: [
            Container(color: Colors.black.withValues(alpha: 0.25)),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("TODAY'S WORD", style: TextStyle(fontSize: 13, letterSpacing: 4, color: Colors.white.withValues(alpha: 0.8))),
                    const SizedBox(height: 16),
                    Text(w[0], style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white, shadows: [Shadow(color: Colors.black26, blurRadius: 20)])),
                    Text(w[2], style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
                    const SizedBox(height: 12),
                    Text(w[1], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                      child: Column(children: [
                        Text('💬 "${w[3]}"', style: const TextStyle(fontSize: 14, color: Colors.white, fontStyle: FontStyle.italic, height: 1.6)),
                        Text('— ${w[4]}', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
                      ]),
                    ),
                    const SizedBox(height: 28),
                    Text('❝ 每日一词 · 即将进入... ❞', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
