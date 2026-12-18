import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../bloc/user_auth_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _timerDone = false;
  bool _navigated = false;
  late final AnimationController _animation;
  static const _splashDuration = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _animation = AnimationController(
      vsync: this,
      duration: _splashDuration,
    )..forward();
    Future.delayed(_splashDuration, () {
      if (!mounted) return;
      _timerDone = true;
      _navigateIfReady();
    });
  }

  void _navigateIfReady() {
    if (!_timerDone || !mounted || _navigated) return;
    final state = context.read<UserAuthBloc>().state;
    if (state is AuthInitial || state is AuthLoading) return;
    _navigated = true;
    if (state is AuthenticatedState) {
      context.go('/loading');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF4D58B);
    return BlocListener<UserAuthBloc, UserAuthState>(
      listener: (context, state) => _navigateIfReady(),
      child: Scaffold(
        backgroundColor: const Color(0xFF061225),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [Color(0xFF174268), Color(0xFF061225)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/png/ibl_logo_l4.png',
                              height: 145,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'INDIAN BIDDING LEAGUE',
                              style: GoogleFonts.russoOne(
                                color: gold,
                                fontSize: 28,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'OWN YOUR DREAM TEAM',
                              style: GoogleFonts.montserrat(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            // L7 - same hammer painter as the loading screen.
                            AnimatedBuilder(
                              animation: _animation,
                              builder: (context, child) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: CustomPaint(
                                      painter: _HammerLoaderPainter(_animation.value),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${(_animation.value * 100).round()}%',
                                    style: GoogleFonts.robotoMono(
                                      color: gold,
                                      fontSize: 14,
                                      height: 1.1,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'LOADING...',
                              style: GoogleFonts.orbitron(
                                color: Colors.white70,
                                fontSize: 11,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'POWERED BY HINGES GAMES',
                    style: GoogleFonts.montserrat(
                      color: gold,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HammerLoaderPainter extends CustomPainter {
  final double progress;
  const _HammerLoaderPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 88);
    const center = Offset.zero;
    canvas.drawCircle(center, 40, Paint()..color = const Color(0xFF102D49));
    final ring = Paint()..style = PaintingStyle.stroke..strokeWidth = 6
      ..strokeCap = StrokeCap.round..color = const Color(0xFF294561);
    canvas.drawCircle(center, 40, ring);
    ring.color = const Color(0xFFF4D58B);
    if (progress > 0) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: 40), -math.pi / 2,
          2 * math.pi * progress, false, ring);
    }
    final dots = Paint()..color = const Color(0x80BFA56A);
    for (var i = 0; i < 48; i++) {
      final angle = i * 2 * math.pi / 48;
      canvas.drawCircle(Offset(33 * math.cos(angle), 33 * math.sin(angle)), .8, dots);
    }
    canvas.rotate(-math.pi / 4);
    canvas.scale(0.80); // Approx. 18 px hammer on the 44 px canvas.
    final hammer = Paint()..shader = const LinearGradient(colors: [
      Color(0xFFFFF0BC), Color(0xFFDDB44F), Color(0xFF977025)
    ]).createShader(const Rect.fromLTWH(-22, -24, 44, 48));
    for (final rect in [const Rect.fromLTWH(-4, -8, 8, 32),
      const Rect.fromLTWH(-17, -21, 34, 16),
      const Rect.fromLTWH(-21, -24, 8, 22),
      const Rect.fromLTWH(13, -24, 8, 22)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), hammer);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _HammerLoaderPainter oldDelegate) => oldDelegate.progress != progress;
}
