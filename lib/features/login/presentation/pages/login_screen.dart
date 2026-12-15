import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

//import 'package:hinges_frontend/core/utils/app_images.dart';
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

    showLoadingDialog(
      context,
      message: message,
    );
  }

  // CLOSE LOADING DIALOG
  void _closeAuthLoading() {
    if (!mounted || !_isLoadingDialogOpen) return;

    _isLoadingDialogOpen = false;

    if (context.canPop()) {
      context.pop();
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

          showMessageDialog(
            context: context,
            icon: const Icon(
              Icons.error_outline,
              color: Colors.red,
            ),
            title: 'Error',
            message: state.message,
          );
        }
      },

      child: Scaffold(
        backgroundColor: const Color(0xFF040E20),

        // H5 BACKGROUND
        body: CustomPaint(
          painter: const _RoyalCarbonPainter(),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenHeight = constraints.maxHeight;

                final scale = (screenHeight / 360)
                    .clamp(0.70, 1.20)
                    .toDouble();

                return SingleChildScrollView(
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

                          // IBL LOGO AND C1 HEADING
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                // AppImages.indianBiddingLeague,
                                'assets/images/png/ibl_logo_l4.png',
                                height: 100 * scale,
                                fit: BoxFit.contain,
                              ),

                              SizedBox(height: 10 * scale),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: 440 * scale,
                                  height: 42 * scale,
                                  child: CustomPaint(
                                    painter:
                                    const _ChampionshipTitlePainter(),
                                    child: Center(
                                      child: Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                          horizontal: 35,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            'INDIAN BIDDING LEAGUE',
                                            maxLines: 1,
                                            style: GoogleFonts.cinzel(
                                              fontSize: 22 * scale,
                                              fontWeight:
                                              FontWeight.w800,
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
                                // icon: FontAwesomeIcons.google,
                                icon: FaIcon(FontAwesomeIcons.google),
                                base: const Color(0xFF183B60),
                                accent: const Color(0xFF84BCE9),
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
                                // icon: Icons.person_outline,
                                icon: const Icon(Icons.person_outline),
                                base: const Color(0xFF123B40),
                                accent: const Color(0xFF62C9BC),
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// T1 CHAMPIONSHIP LOGIN BUTTON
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
        width: 300 * scale,
        height: 42 * scale,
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
                          size: 22 * scale,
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
                          style: GoogleFonts.rajdhani(
                            fontSize: 18 * scale,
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

// T1 CHAMPIONSHIP BUTTON PAINTER
class _LoginButtonPainter extends CustomPainter {
  final Color base;
  final Color accent;

  const _LoginButtonPainter({
    required this.base,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const cut = 10.0;

    final path = Path()
      ..moveTo(cut, 1)
      ..lineTo(size.width - cut, 1)
      ..lineTo(size.width - 1, cut)
      ..lineTo(size.width - 1, size.height - cut)
      ..lineTo(size.width - cut, size.height - 1)
      ..lineTo(cut, size.height - 1)
      ..lineTo(1, size.height - cut)
      ..lineTo(1, cut)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          base,
          Color.lerp(
            base,
            const Color(0xFF07182D),
            0.45,
          )!,
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, fillPaint);

    canvas.drawPath(
      path,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final cornerPaint = Paint()
      ..color = accent
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(cut, 1),
      const Offset(1, cut),
      cornerPaint,
    );

    canvas.drawLine(
      Offset(size.width - cut, size.height - 1),
      Offset(size.width - 1, size.height - cut),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LoginButtonPainter oldDelegate) {
    return oldDelegate.base != base ||
        oldDelegate.accent != accent;
  }
}

// C1 ROYAL CHAMPIONSHIP HEADING
class _ChampionshipTitlePainter extends CustomPainter {
  const _ChampionshipTitlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outerPath = Path()
      ..moveTo(17, 1)
      ..lineTo(w - 17, 1)
      ..lineTo(w - 1, h / 2)
      ..lineTo(w - 17, h - 1)
      ..lineTo(17, h - 1)
      ..lineTo(1, h / 2)
      ..close();

    canvas.drawPath(
      outerPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF19466B),
            Color(0xFF061C38),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      outerPath,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final innerPath = Path()
      ..moveTo(19, 5)
      ..lineTo(w - 19, 5)
      ..lineTo(w - 6, h / 2)
      ..lineTo(w - 19, h - 5)
      ..lineTo(19, h - 5)
      ..lineTo(6, h / 2)
      ..close();

    canvas.drawPath(
      innerPath,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );

    for (final x in [25.0, w - 25]) {
      final diamond = Path()
        ..moveTo(x, h / 2 - 4)
        ..lineTo(x + 4, h / 2)
        ..lineTo(x, h / 2 + 4)
        ..lineTo(x - 4, h / 2)
        ..close();

      canvas.drawPath(
        diamond,
        Paint()..color = AppTheme.borderGold,
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _ChampionshipTitlePainter oldDelegate,
      ) =>
      false;
}

// H5 ROYAL CARBON BACKGROUND
class _RoyalCarbonPainter extends CustomPainter {
  const _RoyalCarbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF143551), Color(0xFF040E20)],
    ).createShader(rect));

    const cell = 12.0;
    final dark = Paint()..color = const Color(0xFF000000).withValues(alpha: .14);
    final light = Paint()..color = const Color(0xFF6C8298).withValues(alpha: .08);
    final weave = Paint()
      ..color = const Color(0xFFBFA56A).withValues(alpha: .07)
      ..strokeWidth = .7;

    canvas.save();
    canvas.clipRect(rect);
    for (int row = 0; row * cell < size.height; row++) {
      for (int col = 0; col * cell < size.width; col++) {
        final x = col * cell;
        final y = row * cell;
        final horizontal = (row + col).isEven;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell),
            horizontal ? dark : light);
        for (final offset in [3.0, 6.0, 9.0]) {
          if (horizontal) {
            canvas.drawLine(Offset(x + 2, y + offset),
                Offset(x + 10, y + offset), weave);
          } else {
            canvas.drawLine(Offset(x + offset, y + 2),
                Offset(x + offset, y + 10), weave);
          }
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RoyalCarbonPainter oldDelegate) => false;
}
