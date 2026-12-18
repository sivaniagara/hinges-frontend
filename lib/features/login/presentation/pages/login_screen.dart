import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:hinges_frontend/core/utils/dialog_box_and_bottom_sheet_utils.dart';
import 'package:hinges_frontend/core/utils/so_loud.dart';
import 'package:hinges_frontend/features/login/presentation/widgets/terms_text.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/user_auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoadingDialogOpen = false;

  final _scrollController = ScrollController();
  DialogRoute<void>? _authDialogRoute;
  NavigatorState? _authNavigator;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
  }

  // SHOW LOADING DIALOG
  void _showAuthLoading(String message) {
    if (!mounted || _isLoadingDialogOpen) return;

    _isLoadingDialogOpen = true;

    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: CustomPaint(
              painter: const _E4DialogPainter(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 28, height: 28,
                        child: CircularProgressIndicator(strokeWidth: 3,
                            color: Color(0xFFF4D58B))),
                    const SizedBox(height: 12),
                    Text(message.toUpperCase(), textAlign: TextAlign.center,
                        style: GoogleFonts.rajdhani(color: const Color(0xFFF4D58B),
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    _authNavigator = navigator;
    _authDialogRoute = route;
    navigator.push(route).whenComplete(() {
      if (identical(_authDialogRoute, route)) {
        _authDialogRoute = null;
        _authNavigator = null;
        _isLoadingDialogOpen = false;
      }
    });
  }

  void _closeAuthLoading() {
    final route = _authDialogRoute;
    final navigator = _authNavigator;
    _authDialogRoute = null;
    _authNavigator = null;
    _isLoadingDialogOpen = false;
    if (route != null && navigator != null && navigator.mounted && route.isActive) {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserAuthBloc, UserAuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          if (state.loading == 'google-signIn') {
            _showAuthLoading('Connecting Google...');
          } else if (state.loading == 'facebook-signIn') {
            _showAuthLoading('Connecting Facebook...');
          } else if (state.loading == 'guest-signIn') {
            _showAuthLoading('Logging in as Guest...');
          }

          return;
        }

        // GOOGLE SIGN-IN CANCELLED
        if (state is EmailSignInState) {
          _closeAuthLoading();
          return;
        }

        // SUCCESSFUL AUTHENTICATION
        if (state is GoogleAuthenticated ||
            state is FacebookAuthenticated ||
            state is GuestAuthenticated) {
          _closeAuthLoading();

          if (!mounted) return;

          context.go('/loading');
          return;
        }

        // AUTHENTICATION ERROR
        if (state is EmailAuthError) {
          _closeAuthLoading();

          if (!mounted) return;

          if (state.message == 'GOOGLE_SIGN_IN_CANCELLED') {
            return;
          }

          showDialog<void>(
            context: context,
            builder: (dialogContext) => Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: CustomPaint(
                  painter: const _E4DialogPainter(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Color(0xFFF4D58B), size: 28),
                        const SizedBox(height: 12),
                        Text('SOMETHING WENT WRONG\nPLEASE TRY AGAIN LATER', textAlign: TextAlign.center,
                            style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFF082F5D),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              foregroundColor: const Color(0xFFF4D58B),
                              side: const BorderSide(color: Color(0xFFF4D58B))),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      },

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenHeight = constraints.maxHeight;

                final scale = (screenHeight / 360)
                    .clamp(0.70, 1.20)
                    .toDouble();

                final screenWidth = constraints.maxWidth;
                final contentWidth = math.min(screenWidth, 492 * scale);

                return Stack(

                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: const _UniformPatternPainter(),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: contentWidth,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: screenHeight,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8 * scale,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceEvenly,
                                children: [

                                  // MAIN IBL LOGO AND C5 HEADING
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/images/png/ibl_logo_l4.png',

                                        height: 100 * scale,
                                        width: 100 * scale,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                      SizedBox(height: 6 * scale),
                                      FittedBox(

                                        fit: BoxFit.scaleDown,
                                        child: SizedBox(
                                          width: 460 * scale,
                                          height: 46 * scale,
                                          child: CustomPaint(
                                            painter:
                                            const _MinimalChampionshipPainter(),
                                            child: Center(
                                              child: Padding(
                                                padding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 35,
                                                  vertical: 6,
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    'INDIAN BIDDING LEAGUE',
                                                    maxLines: 1,
                                                    style: GoogleFonts.russoOne(
                                                      fontSize: 26 * scale,
                                                      fontWeight:
                                                      FontWeight.w400,
                                                      color:
                                                      const Color(0xFFF4D58B),
                                                      letterSpacing: 1,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 4 * scale),
                                      FittedBox(

                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'OWN YOUR DREAM TEAM',
                                          maxLines: 1,
                                          style: GoogleFonts.barlowCondensed(
                                            color: const Color(0xFFF4D58B),
                                            fontSize: 16 * scale,
                                            letterSpacing: 2.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 8 * scale),

                                  // LOGIN BUTTONS
                                  Column(

                                    mainAxisSize: MainAxisSize.min,
                                    children: [

                                      // GOOGLE SIGN-IN
                                      _ChampionshipLoginButton(
                                        title: 'CONTINUE WITH GOOGLE',
                                        icon: const _GoogleMark(),
                                        base: Colors.white,
                                        accent: const Color(0xFF3C4043),
                                        scale: scale,
                                        onPressed: () {
                                          if (_isLoadingDialogOpen) return;

                                          playVibrateOnly();

                                          context.read<UserAuthBloc>().add(
                                            GoogleSignInRequested(),
                                          );
                                        },
                                      ),

                                      SizedBox(height: 10 * scale),

                                      // GUEST SIGN-IN
                                      _ChampionshipLoginButton(
                                        title: 'CONTINUE AS GUEST',
                                        icon: const Icon(Icons.person_outline),
                                        base: const Color(0xFF102D49),
                                        accent: AppTheme.borderGold,
                                        scale: scale,
                                        onPressed: () {
                                          if (_isLoadingDialogOpen) return;

                                          playVibrateOnly();

                                          showGuestNameBottomSheet(
                                            context,
                                            onContinue: (name) {
                                              if (!mounted) return;

                                              context
                                                  .read<UserAuthBloc>()
                                                  .add(
                                                GuestSignInRequested(name),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 8 * scale),

                                  // TERMS AND PRIVACY — SINGLE LINE
                                  const TermsText(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// T3 LOGIN BUTTON
class _ChampionshipLoginButton extends StatelessWidget {
  final String title;
  final Widget icon;
  final Color base;
  final Color accent;
  final double scale;
  final VoidCallback onPressed;

  const _ChampionshipLoginButton({
    required this.title,
    required this.icon,
    required this.base,
    required this.accent,
    required this.scale,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 340 * scale,
        height: 46 * scale,
        child: Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: CustomPaint(
              painter: _LoginButtonPainter(
                base: base,
                accent: accent,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * scale,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 30 * scale,
                      child: IconTheme(
                        data: IconThemeData(
                          size: 24 * scale,
                          color: accent,
                        ),
                        child: icon,
                      ),
                    ),

                    SizedBox(width: 8 * scale),

                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          maxLines: 1,
                          style: GoogleFonts.barlowCondensed(
                            fontSize: 20 * scale,
                            fontWeight: FontWeight.w700,
                            color: accent,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 12 * scale),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// T3 LOGIN BUTTON PAINTER
class _LoginButtonPainter extends CustomPainter {
  final Color base;
  final Color accent;
  const _LoginButtonPainter({required this.base, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      const Radius.circular(5),
    );
    canvas.drawRRect(rect, Paint()..color = base);
    canvas.drawRRect(rect, Paint()
      ..color = base == Colors.white ? const Color(0xFFDADCE0) : accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(covariant _LoginButtonPainter oldDelegate) =>
      oldDelegate.base != base || oldDelegate.accent != accent;
}

// C5 MINIMAL CHAMPIONSHIP HEADING
class _MinimalChampionshipPainter extends CustomPainter {
  const _MinimalChampionshipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final y = size.height - 4;
    final paint = Paint()
      ..color = AppTheme.borderGold
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(size.width * .12, y), Offset(x - 25, y), paint);
    canvas.drawLine(Offset(x + 25, y), Offset(size.width * .88, y), paint);
    for (final dx in [-14.0, 0.0, 14.0]) {
      final r = dx == 0 ? 4.0 : 2.5;
      canvas.drawPath(Path()
        ..moveTo(x + dx, y - r)
        ..lineTo(x + dx + r, y)
        ..lineTo(x + dx, y + r)
        ..lineTo(x + dx - r, y)
        ..close(), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MinimalChampionshipPainter oldDelegate) => false;
}

// Temporary multicolour Google mark; replace with official brand asset for release.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();
  @override
  Widget build(BuildContext context) {
    final size = IconTheme.of(context).size ?? 24;
    return Center(child: CustomPaint(size: Size.square(size), painter: const _GoogleMarkPainter()));
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final rect = Rect.fromCircle(center: const Offset(12, 12), radius: 9);
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 4;
    canvas.drawArc(rect, 3.75, 2.05, false, p..color = const Color(0xFFEA4335));
    canvas.drawArc(rect, 2.55, 1.2, false, p..color = const Color(0xFFFBBC05));
    canvas.drawArc(rect, .65, 1.9, false, p..color = const Color(0xFF34A853));
    canvas.drawArc(rect, 0, .65, false, p..color = const Color(0xFF4285F4));
    canvas.drawLine(const Offset(12, 12), const Offset(23, 12), p);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}




// Uniform checkerboard watermark behind all foreground content.
class _UniformPatternPainter extends CustomPainter {
  const _UniformPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const pitch = 72.0;
    const patternOpacity = 0.12; // Visible test setting; reduce after approval.
    const margin = 20.0;
    if (size.width < 2 * margin || size.height < 2 * margin) return;

    final columns = ((size.width - 2 * margin) / pitch).floor() + 1;
    final rows = ((size.height - 2 * margin) / pitch).floor() + 1;
    final firstX = (size.width - (columns - 1) * pitch) / 2;
    final firstY = (size.height - (rows - 1) * pitch) / 2;
    final paint = Paint()
      ..color = const Color(0xFFBFA56A).withValues(alpha: patternOpacity);
    final hammer = Path()..fillType = PathFillType.nonZero
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-14,-14,28,12), const Radius.circular(2)))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-17,-16,6,16), const Radius.circular(2)))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(11,-16,6,16), const Radius.circular(2)))
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-3,-3,6,22), const Radius.circular(2)));

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final centre = Offset(firstX + col * pitch, firstY + row * pitch);
        if ((row + col).isEven) {
          canvas.save();
          canvas.translate(centre.dx, centre.dy);
          canvas.rotate(-math.pi / 4);
          canvas.scale(.78);
          canvas.drawPath(hammer, paint);
          canvas.restore();
        } else {
          for (final radius in [14.0, 10.0]) {
            final count = (2 * math.pi * radius / 4.0).round();
            for (var i = 0; i < count; i++) {
              final angle = 2 * math.pi * i / count;
              canvas.drawCircle(
                centre + Offset(radius * math.cos(angle), radius * math.sin(angle)),
                1.15,
                paint,
              );
            }
          }
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _UniformPatternPainter oldDelegate) => false;
}

class _E4DialogPainter extends CustomPainter {
  const _E4DialogPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4 || size.height <= 4) return;
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final plate = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(plate, Paint()..color = const Color(0xFF102D49));
    canvas.drawRRect(plate, Paint()
      ..color = const Color(0xFF496078)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);
    final accent = Paint()
      ..color = const Color(0xFFF4D58B)
      ..strokeWidth = 2;
    final half = rect.width * 0.186;
    final x = rect.center.dx;
    for (final y in [rect.top, rect.bottom]) {
      canvas.drawLine(Offset(x - half, y), Offset(x + half, y), accent);
    }
  }

  @override
  bool shouldRepaint(covariant _E4DialogPainter oldDelegate) => false;
}
