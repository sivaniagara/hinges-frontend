import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:hinges_frontend/core/utils/dialog_box_and_bottom_sheet_utils.dart';
import 'package:hinges_frontend/core/utils/so_loud.dart';
import 'package:hinges_frontend/features/login/presentation/widgets/terms_text.dart';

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
      barrierColor: Colors.black.withValues(alpha: 0.80),
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 260),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 260,
              child: CustomPaint(
                painter: const _E4DialogPainter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 28, height: 28,
                          child: CircularProgressIndicator(strokeWidth: 3,
                              color: Color(0xFFF4D58B))),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          message.toUpperCase(),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.oxanium(
                            color: const Color(0xFFF4D58B),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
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
            barrierDismissible: true,
            barrierColor: Colors.black.withValues(alpha: 0.80),
            builder: (dialogContext) => Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.all(20),
              constraints: const BoxConstraints(maxWidth: 300),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 300,
                  child: CustomPaint(
                    painter: const _E4DialogPainter(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: Color(0xFFF4D58B), size: 28),
                          const SizedBox(height: 12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'SOMETHING WENT WRONG\nPLEASE TRY AGAIN LATER',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              softWrap: false,
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // EP1 / CB1: 34px visible plate within a
                          // minimum 44px interactive button. Keep H feedback.
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF082F5D),
                              backgroundColor: Colors.transparent,
                              minimumSize: const Size(44, 44),
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.standard,
                              shape: BeveledRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: GoogleFonts.oxanium(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () {
                              playCommonButtonFeedback(CommonButtonFeedback.standard);
                              Navigator.of(dialogContext).pop();
                            },
                            child: CustomPaint(
                              painter: const _ErrorOkButtonPainter(),
                              child: SizedBox(
                                height: 34,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 4,
                                  ),
                                  child: Center(
                                    widthFactor: 1,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: const Text('OK'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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
          // LG1: clean radial gradient. No D or checkerboard pattern.
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.45, -0.15),
              radius: 1.1,
              colors: [Color(0xFF174268), Color(0xFF061225)],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                if (w <= 0 || h <= 0) {
                  return const SizedBox.shrink();
                }
                final split = w >= 560 && w > h;
                final scale = (split
                    ? math.min(w / 840, h / 360)
                    : math.min(w / 400, h / 620))
                    .clamp(0.70, 1.35)
                    .toDouble();
                final horizontalPadding = math.max(12.0, 22 * scale);
                final verticalPadding = math.max(8.0, 12 * scale);

                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, h - verticalPadding * 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (split)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 52,
                                child: _buildBrand(scale, split: true),
                              ),
                              SizedBox(width: 16 * scale),
                              Container(
                                width: 1,
                                height: 268 * scale,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x00F4D58B),
                                      Color(0xB3F4D58B),
                                      Color(0xB3F4D58B),
                                      Color(0x00F4D58B),
                                    ],
                                    stops: [0, .2, .8, 1],
                                  ),
                                ),
                              ),
                              SizedBox(width: 16 * scale),
                              Expanded(
                                flex: 48,
                                child: _buildLoginOptions(context, scale),
                              ),
                            ],
                          )
                        else ...[
                          _buildBrand(scale, split: false),
                          SizedBox(height: 24 * scale),
                          _buildLoginOptions(context, scale),
                        ],
                        SizedBox(height: 20 * scale),
                        // Existing legal links remain unchanged.
                        const TermsText(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand(double scale, {required bool split}) {
    const gold = Color(0xFFF4D58B);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/png/ibl_logo_l4.png',
          width: (split ? 168 : 138) * scale,
          height: (split ? 168 : 138) * scale,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
        SizedBox(height: 11 * scale),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'INDIAN BIDDING LEAGUE',
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: GoogleFonts.russoOne(
              color: gold,
              fontSize: 26 * scale,
              letterSpacing: .6,
            ),
          ),
        ),
        SizedBox(height: 9 * scale),
        SizedBox(
          width: 250 * scale,
          height: 10 * scale,
          child: const CustomPaint(painter: _LoginDL1Painter()),
        ),
        SizedBox(height: 8 * scale),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'OWN YOUR DREAM TEAM',
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: GoogleFonts.cinzel(
              color: gold,
              fontSize: 16 * scale,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginOptions(BuildContext context, double scale) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // SI1 — mirrored golden championship flourishes.
        SizedBox(
          width: 340 * scale,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 12 * scale,
                  child: const CustomPaint(
                    painter: _SignInFlourishPainter(),
                  ),
                ),
              ),
              SizedBox(width: 12 * scale),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 42 * scale,
                  child: CustomPaint(
                    painter: const _SignInHeaderPainter(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20 * scale,
                        vertical: 6 * scale,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'SIGN IN',
                            maxLines: 1,
                            softWrap: false,
                            style: GoogleFonts.russoOne(
                              color: const Color(0xFFF4D58B),
                              fontSize: math.min(26.0, 26 * scale),
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12 * scale),
              Expanded(
                child: SizedBox(
                  height: 12 * scale,
                  child: const CustomPaint(
                    painter: _SignInFlourishPainter(mirror: true),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * scale),
        _ChampionshipLoginButton(
          title: 'CONTINUE WITH GOOGLE',
          icon: const _GoogleMark(),
          base: Colors.white,
          accent: const Color(0xFF3C4043),
          scale: scale,
          onPressed: () {
            if (_isLoadingDialogOpen) return;
            playCommonButtonFeedback(CommonButtonFeedback.standard);
            context.read<UserAuthBloc>().add(GoogleSignInRequested());
          },
        ),
        SizedBox(height: 12 * scale),
        // The existing Facebook placeholder behaviour is retained.
        // No "coming soon" subtitle appears on the button.
        _ChampionshipLoginButton(
          title: 'CONTINUE WITH FACEBOOK',
          icon: const Icon(Icons.facebook),
          base: const Color(0xFF263F62),
          accent: Colors.white,
          scale: scale,
          onPressed: () {
            if (_isLoadingDialogOpen) return;
            playCommonButtonFeedback(CommonButtonFeedback.unavailable);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    'FACEBOOK LOGIN COMING SOON',
                    style: GoogleFonts.montserrat(
                      color: const Color(0xFFF4D58B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  backgroundColor: const Color(0xFF102D49),
                ),
              );
          },
        ),
        SizedBox(height: 12 * scale),
        _ChampionshipLoginButton(
          title: 'CONTINUE AS GUEST',
          icon: const Icon(Icons.person_rounded),
          base: const Color(0xFF082F5D),
          accent: const Color(0xFFF4D58B),
          scale: scale,
          onPressed: () {
            if (_isLoadingDialogOpen) return;
            playCommonButtonFeedback(CommonButtonFeedback.standard);
            showGuestNameBottomSheet(
              context,
              onContinue: (name) {
                if (!mounted) return;
                context.read<UserAuthBloc>().add(GuestSignInRequested(name));
              },
            );
          },
        ),
      ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, 340 * scale);
        final height = math.max(48.0, 52 * scale);
        final padding = math.min(16 * scale, width * .06);
        final iconWidth = math.min(30 * scale, width * .15);
        final iconSize = math.min(24 * scale, iconWidth);

        final labelStyle = GoogleFonts.oxanium(
          fontSize: math.min(17.0, 17 * scale),
          fontWeight: FontWeight.w700,
          color: accent,
          letterSpacing: 0.8,
        );
        const labels = [
          'CONTINUE WITH GOOGLE',
          'CONTINUE WITH FACEBOOK',
          'CONTINUE AS GUEST',
        ];
        // F: retain a responsive gap, without a divider consuming text space.
        final labelGap = math.min(8 * scale, width * .04);
        final endGap = math.min(5 * scale, width * .025);

        return Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: width,
            height: height,
            child: Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPressed,
                child: CustomPaint(
                  painter: _LoginButtonPainter(base: base, accent: accent),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: padding),
                    child: Row(
                      children: [
                        SizedBox(
                          width: iconWidth,
                          height: iconWidth,
                          child: IconTheme(
                            data: IconThemeData(
                              size: iconSize,
                              color: accent,
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: iconSize,
                                  height: iconSize,
                                  child: icon,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: labelGap),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            // All three buttons share the natural dimensions
                            // of the largest rendered label. Only this button's
                            // label is visible; the others reserve layout space
                            // without painting or exposing duplicate semantics.
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                for (final label in labels)
                                  Visibility(
                                    visible: label == title,
                                    maintainSize: true,
                                    maintainAnimation: true,
                                    maintainState: true,
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.visible,
                                      textAlign: TextAlign.center,
                                      style: labelStyle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: endGap),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = base);
    canvas.drawRRect(rect, Paint()
      ..color = base == Colors.white
          ? const Color(0xFFDADCE0)
          : base == const Color(0xFF263F62)
          ? const Color(0xFF476384)
          : accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(covariant _LoginButtonPainter oldDelegate) =>
      oldDelegate.base != base || oldDelegate.accent != accent;
}

// DL1 — gold triple-diamond divider, consistent with the IBL brand.
class _LoginDL1Painter extends CustomPainter {
  const _LoginDL1Painter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final x = size.width / 2;
    final y = size.height / 2;
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00D9B76A),
          Color(0xFFF4D58B),
          Color(0xFFF4D58B),
          Color(0x00D9B76A),
        ],
        stops: [0, .4, .6, 1],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, y), Offset(x - 15, y), paint);
    canvas.drawLine(Offset(x + 15, y), Offset(size.width, y), paint);
    final gold = Paint()..color = const Color(0xFFF4D58B);
    for (final dx in [-10.0, 0.0, 10.0]) {
      final r = dx == 0 ? 3.2 : 2.0;
      canvas.drawPath(
        Path()
          ..moveTo(x + dx, y - r)
          ..lineTo(x + dx + r, y)
          ..lineTo(x + dx, y + r)
          ..lineTo(x + dx - r, y)
          ..close(),
        gold,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LoginDL1Painter oldDelegate) => false;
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




/// Compact angular login loading and EP1 error containers.
class _E4DialogPainter extends CustomPainter {
  const _E4DialogPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 4 || h < 4) return;
    final cut = math.min(12.0, math.min(w, h) / 4);
    final plate = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();
    canvas.drawPath(
      plate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF19466B), Color(0xFF061C38)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      plate,
      Paint()
        ..color = const Color(0xFFD9B76A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.bevel,
    );
  }

  @override
  bool shouldRepaint(covariant _E4DialogPainter oldDelegate) => false;
}

// SI1 — gold line and two diamonds, mirrored for the right side.
class _SignInFlourishPainter extends CustomPainter {
  final bool mirror;

  const _SignInFlourishPainter({this.mirror = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 20 || size.height <= 0) return;
    canvas.save();
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final y = size.height / 2;
    final linePaint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, y),
      Offset(size.width - 21, y),
      linePaint,
    );

    final diamondPaint = Paint()
      ..color = const Color(0xFFF4D58B);
    final radius = math.min(3.5, size.height / 2);
    for (final x in [size.width - 15, size.width - 5]) {
      final diamond = Path()
        ..moveTo(x, y - radius)
        ..lineTo(x + radius, y)
        ..lineTo(x, y + radius)
        ..lineTo(x - radius, y)
        ..close();
      canvas.drawPath(diamond, diamondPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SignInFlourishPainter oldDelegate) =>
      oldDelegate.mirror != mirror;
}

/// CB1 — the approved metallic-gold OK button for EP1.
class _ErrorOkButtonPainter extends CustomPainter {
  const _ErrorOkButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = math.min(34.0, size.height);
    if (w < 2 || h < 2) return;

    // Y: keep the original visible CB1 height, with a 44px tap target.
    canvas.save();
    canvas.translate(0, (size.height - h) / 2);
    final cut = math.min(8.0, math.min(w, h) / 4);

    final path = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF4D58B),
            Color(0xFFD6A63F),
            Color(0xFFB1812D),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE7A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.bevel,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ErrorOkButtonPainter oldDelegate) => false;
}

/// W — approved HN2 geometry for SIGN IN.
class _SignInHeaderPainter extends CustomPainter {
  const _SignInHeaderPainter();
  static const Color accent = Color(0xFFD9B76A);
  static const Color base = Color(0xFF19466B);
  static const Color dark = Color(0xFF061C38);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 32 || h < 12) return;

    final notch = (h * .19).clamp(2.0, w * .08).toDouble();
    final step = h * .22;
    final left = 1.0;
    final right = w - 1;
    final top = 1.0;
    final bottom = h - 1;

    final outer = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, top + step)
      ..lineTo(right - notch, top + step)
      ..lineTo(right - notch, bottom - step)
      ..lineTo(right, bottom - step)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, bottom - step)
      ..lineTo(left + notch, bottom - step)
      ..lineTo(left + notch, top + step)
      ..lineTo(left, top + step)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, dark],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.miter,
    );

    // HN2's slim upper and lower inset rails.
    final railInset = (h * .50).clamp(5.0, w * .20).toDouble();
    final railY = h * .14;
    final railPaint = Paint()
      ..color = accent.withValues(alpha: .78)
      ..strokeWidth = .65;
    canvas.drawLine(
      Offset(railInset, railY),
      Offset(w - railInset, railY),
      railPaint,
    );
    canvas.drawLine(
      Offset(railInset, h - railY),
      Offset(w - railInset, h - railY),
      railPaint,
    );

    // Matching vertical championship accents.
    final sideX = left + notch + h * .13;
    final sidePaint = Paint()
      ..color = const Color(0xFFF4D58B)
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    for (final x in [sideX, w - sideX]) {
      canvas.drawLine(
        Offset(x, h * .27),
        Offset(x, h * .73),
        sidePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SignInHeaderPainter oldDelegate) => false;
}
