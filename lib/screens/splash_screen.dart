import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    // Navigate to Home or Login Screen based on auth state after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        if (FirebaseAuth.instance.currentUser != null) {
          Navigator.of(context).pushReplacementNamed('/home');
        } else {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyStyleTheme.backgroundIvory,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Symbol (Premium fashion/hanger inspired design)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: MyStyleTheme.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: MyStyleTheme.textInk.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(40, 40),
                    painter: HangerPainter(MyStyleTheme.primaryPlum),
                  ),
                ),
              ),
              const SizedBox(height: MyStyleTheme.spacingUnit * 3),
              // App Name
              Text(
                'MyStyle',
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: MyStyleTheme.textInk,
                ),
              ),
              const SizedBox(height: MyStyleTheme.spacingUnit),
              // Tagline
              Text(
                'Your wardrobe, organized.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.5,
                  color: MyStyleTheme.mutedSlate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HangerPainter extends CustomPainter {
  final Color color;
  HangerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    
    // Draw hanger hook
    path.moveTo(size.width * 0.5, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.6, size.height * 0.1,
      size.width * 0.5, size.height * 0.1,
    );
    path.quadraticBezierTo(
      size.width * 0.4, size.height * 0.1,
      size.width * 0.42, size.height * 0.22,
    );

    // Draw hanger triangle body
    path.moveTo(size.width * 0.5, size.height * 0.4);
    path.lineTo(size.width * 0.1, size.height * 0.75);
    path.lineTo(size.width * 0.9, size.height * 0.75);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
