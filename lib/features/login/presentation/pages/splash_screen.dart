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
  static const Color gold = Color(0xFFF4D58B);

  // ==========================================
  // INITIALISATION
  // ==========================================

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

  // ==========================================
  // AUTHENTICATION AND NAVIGATION
  // ==========================================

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

  // ==========================================
  // MAIN SPLASH SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserAuthBloc, UserAuthState>(
      listener: (context, state) => _navigateIfReady(),
      child: Scaffold(
        backgroundColor: const Color(0xFF061225),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [
                Color(0xFF174268),
                Color(0xFF061225),
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // F: fit to the available safe-area dimensions, not the
                // phone's physical pixels. Keep the footer independent.
                if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
                  return const SizedBox.shrink();
                }
                final compact = constraints.maxHeight < 340 ||
                    constraints.maxWidth < 480;
                final veryShort = constraints.maxHeight < 220;
                final horizontalPadding = compact ? 8.0 : 12.0;
                final verticalPadding = compact ? 6.0 : 12.0;

                // F: retain a finite natural canvas for exceptionally short
                // windows. The whole splash fits without scrolling.
                final content = SizedBox(
                  width: constraints.maxWidth,
                  height: veryShort ? 220.0 : constraints.maxHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // K: same IBL brand asset as Home.
                                  Image.asset(
                                    'assets/images/png/ibl_logo_l4.png',
                                    height: compact ? 125 : 145,
                                    width: compact ? 125 : 145,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                  SizedBox(height: compact ? 6 : 8),
                                  Text(
                                    'INDIAN BIDDING LEAGUE',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: GoogleFonts.russoOne(
                                      color: gold,
                                      fontSize: 28,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  SizedBox(height: compact ? 7 : 10),
                                  const SizedBox(
                                    width: 320,
                                    height: 10,
                                    child: CustomPaint(
                                      painter: _DL1DividerPainter(),
                                    ),
                                  ),
                                  SizedBox(height: compact ? 7 : 10),
                                  Text(
                                    'OWN YOUR DREAM TEAM',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: GoogleFonts.cinzel(
                                      color: gold,
                                      fontSize: 16,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  //SizedBox(height: compact ? 12 : 18),
                                  SizedBox(height: compact ? 18 : 24),
                                  // Original five-dot animation, with
                                  // invisible dots retaining their space.
                                  AnimatedBuilder(
                                    animation: _animation,
                                    builder: (context, child) {
                                      final dotCount =
                                          (_animation.value * 5)
                                              .floor()
                                              .clamp(0, 4)
                                              .toInt() +
                                              1;
                                      final loadingStyle =
                                      GoogleFonts.oxanium(
                                        color: gold,
                                        fontSize: 12,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.w600,
                                      );

                                      return Text.rich(
                                        TextSpan(
                                          style: loadingStyle,
                                          children: [
                                            const TextSpan(text: 'LOADING'),
                                            TextSpan(text: '.' * dotCount),
                                            TextSpan(
                                              text: '.' * (5 - dotCount),
                                              style: const TextStyle(
                                                color: Colors.transparent,
                                              ),
                                            ),
                                          ],
                                        ),
                                        maxLines: 1,
                                        softWrap: false,
                                        textAlign: TextAlign.center,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 12),
                        // Bound the footer horizontally and vertically,
                        // including at larger accessibility text scales.
                        SizedBox(
                          height: compact ? 22 : 26,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'POWERED BY HINGES GAMES',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                softWrap: false,
                                style: GoogleFonts.montserrat(
                                  color: gold,
                                  //color: const Color(0xFFA9B7C9),
                                  fontSize: 11,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

                return veryShort
                    ? Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: content,
                  ),
                )
                    : content;
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// DL1 - GOLDEN TRIPLE DIAMOND DIVIDER
// ==========================================

class _DL1DividerPainter extends CustomPainter {
  const _DL1DividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFFF4D58B);

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // LEFT GRADIENT LINE

    final leftPaint = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0x00F4D58B),
          gold,
        ],
      ).createShader(
        Rect.fromLTRB(
          0,
          0,
          centerX - 24,
          size.height,
        ),
      );

    // RIGHT GRADIENT LINE

    final rightPaint = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          gold,
          Color(0x00F4D58B),
        ],
      ).createShader(
        Rect.fromLTRB(
          centerX + 24,
          0,
          size.width,
          size.height,
        ),
      );

    canvas.drawLine(
      Offset(0, centerY),
      Offset(centerX - 24, centerY),
      leftPaint,
    );

    canvas.drawLine(
      Offset(centerX + 24, centerY),
      Offset(size.width, centerY),
      rightPaint,
    );

    // GOLDEN DIAMONDS

    final diamondPaint = Paint()
      ..color = gold
      ..style = PaintingStyle.fill;

    void drawDiamond(double x, double radius) {
      final path = Path()
        ..moveTo(x, centerY - radius)
        ..lineTo(x + radius, centerY)
        ..lineTo(x, centerY + radius)
        ..lineTo(x - radius, centerY)
        ..close();

      canvas.drawPath(path, diamondPaint);
    }

    drawDiamond(centerX - 14, 2.5);
    drawDiamond(centerX, 5);
    drawDiamond(centerX + 14, 2.5);
  }

  @override
  bool shouldRepaint(
      covariant _DL1DividerPainter oldDelegate,
      ) =>
      false;
}
