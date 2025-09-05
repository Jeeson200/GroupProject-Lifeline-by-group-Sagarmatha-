import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    setState(() {
      _opacity = 0.0;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textWidth = _getTextWidth(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      body: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 500),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: textWidth,
                child: Image.asset(
                  'assets/lifeline_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Fast. Safe. Connected.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  color: Color(0xFFA82010),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getTextWidth(BuildContext context) {
    const textStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 18,
      color: Color(0xFFA82010),
      fontWeight: FontWeight.bold,
    );
    final textSpan = const TextSpan(
      text: 'Fast. Safe. Connected.',
      style: textStyle,
    );
    final tp = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    tp.layout();
    return tp.width;
  }
}
