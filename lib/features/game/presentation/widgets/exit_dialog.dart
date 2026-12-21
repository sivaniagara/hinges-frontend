import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette, HomeFunctionalIcons;
import '../bloc/game_bloc.dart';

class ExitDialog extends StatelessWidget {
  final String title;
  final VoidCallback? onTapYes;
  // Explicit opt-in for common screens; gameplay callers retain existing behavior.
  final bool useCommonFeedback;

  // Z: null keeps the original Home blue/gold palette.
  // Auction callers should pass the actual active mode.
  final AuctionModeEnum? mode;

  const ExitDialog({
    super.key,
    this.title = 'ARE YOU SURE YOU WANT TO QUIT',
    this.onTapYes,
    this.mode,
    this.useCommonFeedback = false,
  });

  void _handleYes(BuildContext context) {
    if (onTapYes != null) {
      onTapYes!();
      return;
    }

    final homeState = context.read<HomeBloc>().state;
    final gameState = context.read<GameBloc>().state;

    if (homeState is HomeLoaded &&
        gameState is GameLoaded) {
      context.read<GameBloc>().add(
        ExitMatch(
          userId: homeState.userData.userId,
          matchId: gameState.gameData.matchId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMode = mode;
    final palette = activeMode == null ? null : AuctionModePalette.of(activeMode);
    final accent = palette?.accent ?? AppTheme.borderGold;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 400,
        child: CustomPaint(
          painter: _ExitPanelPainter(palette),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              18, useCommonFeedback ? 14 : 20, 18, useCommonFeedback ? 32 : 26,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // W — ELITE CHAMPIONSHIP HEADING
                SizedBox(
                  width: 260,
                  height: 38,
                  child: CustomPaint(
                    painter: _ExitTitlePainter(palette),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 34),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(HomeFunctionalIcons.exit,
                                  color: HomeFunctionalIcons.color, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                'EXIT',
                                maxLines: 1,
                                softWrap: false,
                                style: GoogleFonts.cinzel(
                                  color: accent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // CONFIRMATION QUESTION
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    decoration: TextDecoration.none,
                  ),
                ),

                const SizedBox(height: 20),

                // E1 — EMERALD & CRIMSON BUTTONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ExitButton(
                      label: 'YES',
                      base: const Color(0xFF123B40),
                      accent: const Color(0xFF62C9BC),
                      expandedHitTarget: useCommonFeedback,
                      onTap: () {
                        if (useCommonFeedback) {
                          playCommonButtonFeedback(CommonButtonFeedback.confirmation);
                        }
                        _handleYes(context);
                      },
                    ),

                    const SizedBox(width: 24),

                    _ExitButton(
                      label: 'NO',
                      base: const Color(0xFF40252E),
                      accent: const Color(0xFFE79A9A),
                      expandedHitTarget: useCommonFeedback,
                      onTap: () {
                        if (useCommonFeedback) {
                          playCommonButtonFeedback(CommonButtonFeedback.navigation);
                        }
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// T1 — CHAMPIONSHIP BUTTON
// ======================================================

class _ExitButton extends StatelessWidget {
  final String label;
  final Color base;
  final Color accent;
  final VoidCallback onTap;
  final bool expandedHitTarget;

  const _ExitButton({
    required this.label,
    required this.base,
    required this.accent,
    required this.onTap,
    this.expandedHitTarget = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 120,
        height: expandedHitTarget ? 44 : 38,
        child: Center(
          child: SizedBox(
            width: 120,
            height: expandedHitTarget ? 34 : 38,
            child: CustomPaint(
              //painter: _ExitButtonPainter(base: base, accent: accent),
              painter: expandedHitTarget
                  ? _CommonExitButtonPainter(base: base, accent: accent)
                  : _ExitButtonPainter(base: base, accent: accent),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: GoogleFonts.oxanium(
                        color: accent,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// T1 — CHAMPIONSHIP POPUP CONTAINER
// ======================================================

class _ExitPanelPainter extends CustomPainter {
  final AuctionModePalette? palette;
  const _ExitPanelPainter(this.palette);
  Color get accent => palette?.accent ?? AppTheme.borderGold;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const c = 14.0;
    final rect = Offset.zero & size;

    final path = Path()
      ..moveTo(c, 1)
      ..lineTo(w - c, 1)
      ..lineTo(w - 1, c)
      ..lineTo(w - 1, h - c)
      ..lineTo(w - c, h - 1)
      ..lineTo(c, h - 1)
      ..lineTo(1, h - c)
      ..lineTo(1, c)
      ..close();

    // Z — active auction palette, or original Home navy gradient.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (palette?.base ?? const Color(0xFF173B5D))
                .withValues(alpha: 0.96),
            (palette?.dark ?? const Color(0xFF07182D))
                .withValues(alpha: 0.94),
          ],
        ).createShader(rect),
    );

    // Gold outer border
    final border = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawPath(path, border);

    // Championship corner accents
    final corners = Path()
    // Top left
      ..moveTo(6, 32)
      ..lineTo(6, 16)
      ..lineTo(16, 6)
      ..lineTo(32, 6)

    // Top right
      ..moveTo(w - 32, 6)
      ..lineTo(w - 16, 6)
      ..lineTo(w - 6, 16)
      ..lineTo(w - 6, 32)

    // Bottom left
      ..moveTo(6, h - 32)
      ..lineTo(6, h - 16)
      ..lineTo(16, h - 6)
      ..lineTo(32, h - 6)

    // Bottom right
      ..moveTo(w - 32, h - 6)
      ..lineTo(w - 16, h - 6)
      ..lineTo(w - 6, h - 16)
      ..lineTo(w - 6, h - 32);

    canvas.drawPath(
      corners,
      Paint()
        ..color = palette?.accent ?? const Color(0xFFF4D58B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(
      covariant _ExitPanelPainter oldDelegate,
      ) => oldDelegate.palette != palette;
}

// ======================================================
// C1 — ROYAL CHAMPIONSHIP TITLE
// ======================================================

/// W — approved HN2 header, preserving the active Z mode palette.
class _ExitTitlePainter extends CustomPainter {
  final AuctionModePalette? palette;
  const _ExitTitlePainter(this.palette);

  Color get accent => palette?.accent ?? AppTheme.borderGold;
  Color get base => palette?.base ?? const Color(0xFF19466B);
  Color get dark => palette?.dark ?? const Color(0xFF061C38);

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

    // W: slim upper and lower inset rails.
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
      ..color = palette?.accent ?? const Color(0xFFF4D58B)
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
  bool shouldRepaint(covariant _ExitTitlePainter oldDelegate) =>
      oldDelegate.palette != palette;
}

// ======================================================
// T1 — YES / NO BUTTON PAINTER
// ======================================================

class _ExitButtonPainter extends CustomPainter {
  final Color base;
  final Color accent;

  _ExitButtonPainter({
    required this.base,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const c = 8.0;

    final path = Path()
      ..moveTo(c, 1)
      ..lineTo(w - c, 1)
      ..lineTo(w - 1, c)
      ..lineTo(w - 1, h - c)
      ..lineTo(w - c, h - 1)
      ..lineTo(c, h - 1)
      ..lineTo(1, h - c)
      ..lineTo(1, c)
      ..close();

    canvas.drawPath(
      path,
      Paint()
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
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(
      covariant _ExitButtonPainter oldDelegate,
      ) {
    return oldDelegate.base != base ||
        oldDelegate.accent != accent;
  }
}
class _CommonExitButtonPainter extends CustomPainter {
  final Color base;
  final Color accent;

  const _CommonExitButtonPainter({
    required this.base,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const c = 10.0;

    final path = Path()
      ..moveTo(c, 1)
      ..lineTo(w - c, 1)
      ..lineTo(w - 1, c)
      ..lineTo(w - 1, h - c)
      ..lineTo(w - c, h - 1)
      ..lineTo(c, h - 1)
      ..lineTo(1, h - c)
      ..lineTo(1, c)
      ..close();

    canvas.drawPath(
      path,
      Paint()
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
        ).createShader(Offset.zero & size),
    );

    final border = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawPath(path, border);

    // Matching Log Out inset corner design.
    final corners = Path()
      ..moveTo(6, 29)
      ..lineTo(6, 13)
      ..lineTo(13, 6)
      ..lineTo(29, 6)
      ..moveTo(w - 29, h - 6)
      ..lineTo(w - 13, h - 6)
      ..lineTo(w - 6, h - 13)
      ..lineTo(w - 6, h - 29);

    canvas.drawPath(
      corners,
      border..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(
      covariant _CommonExitButtonPainter oldDelegate,
      ) {
    return oldDelegate.base != base ||
        oldDelegate.accent != accent;
  }
}