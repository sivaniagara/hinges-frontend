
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

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;

      _timerDone = true;
      _navigateIfReady();
    });
  }

  void _navigateIfReady() {
    if (!_timerDone || !mounted || _navigated) return;

    final state = context.read<UserAuthBloc>().state;

    // Wait until authentication initialization completes.
    if (state is AuthInitial || state is AuthLoading) {
      return;
    }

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

        // H1 - Championship Hexagon Background
        body: CustomPaint(
          painter: const _ChampionshipHexagonPainter(),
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

                            // L4 - Sapphire Gold IBL Logo
                            Image.asset(
                              'assets/images/png/ibl_logo_l4.png',
                              height: 145,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'INDIAN BIDDING LEAGUE',
                              style: GoogleFonts.cinzel(
                                color: gold,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              'OWN YOUR DREAM TEAM',
                              style: GoogleFonts.rajdhani(
                                color: Colors.white70,
                                fontSize: 13,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 18),

                            SizedBox(
                              width: 220,
                              height: 5,
                              child: AnimatedBuilder(
                                animation: _animation,
                                builder: (context, child) =>
                                    ClipRRect(
                                      borderRadius:
                                      BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: _animation.value,
                                        backgroundColor: Colors.white12,
                                        color: gold,
                                      ),
                                    ),
                              ),
                            ),

                            const SizedBox(height: 9),

                            Text(
                              'LOADING...',
                              style: GoogleFonts.rajdhani(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Text(
                    'POWERED BY HINGES GAMES',
                    style: GoogleFonts.rajdhani(
                      color: gold,
                      fontSize: 12,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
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

// ======================================================
// H1 - CHAMPIONSHIP HEXAGON BACKGROUND
// ======================================================

class _ChampionshipHexagonPainter extends CustomPainter {
  const _ChampionshipHexagonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Deep navy championship gradient.
    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF123451),
          Color(0xFF061225),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    // Subtle gold hexagonal pattern.
    final hexagonPaint = Paint()
      ..color = const Color(0xFFBFA56A).withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..isAntiAlias = true;

    const double radius = 24.0;

    const double horizontalSpacing = radius * 1.5;

    final double verticalSpacing = math.sqrt(3) * radius;

    final int columns =
        (size.width / horizontalSpacing).ceil() + 1;

    final int rows =
        (size.height / verticalSpacing).ceil() + 1;

    canvas.save();
    canvas.clipRect(rect);

    for (int column = 0; column <= columns; column++) {
      for (int row = -1; row <= rows; row++) {
        final double centerX = column * horizontalSpacing;

        final double centerY =
            row * verticalSpacing +
                (column.isOdd ? verticalSpacing / 2 : 0.0);

        final path = Path();

        for (int side = 0; side < 6; side++) {
          final double angle = math.pi / 3 * side;

          final double x =
              centerX + radius * math.cos(angle);

          final double y =
              centerY + radius * math.sin(angle);

          if (side == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }

        path.close();

        canvas.drawPath(path, hexagonPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
      covariant _ChampionshipHexagonPainter oldDelegate,
      ) =>
      false;
}
