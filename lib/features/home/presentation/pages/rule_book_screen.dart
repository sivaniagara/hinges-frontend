import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette, HomeFunctionalIcons;


class RuleBookScreen extends StatelessWidget {
  const RuleBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: CustomPaint(painter: _GoldenCircuitPainter(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(children: [
              const _RuleBookHeader(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth < 550
                        ? constraints.maxWidth : 550.0;
                    final compact = width < 440 || constraints.maxHeight < 230;
                    final gap = compact ? 12.0 : 20.0;
                    final height = constraints.maxHeight < 260
                        ? constraints.maxHeight : 260.0;

                    // RB1 — preserve the 2 × 2 grid and original maximum size.
                    // On extremely short displays, allow the grid to scroll.
                    Widget grid(double gridHeight) => SizedBox(
                      width: width,
                      height: gridHeight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: RuleCard(
                                      shakeTravel: math.max(0.0, gap / 2 - 1),
                                      title1: 'MINI AUCTION',
                                      title2: 'LITE',
                                      isLocked: false,
                                      cardColor: AuctionModePalette.of(
                                          AuctionModeEnum.miniAuctionLite).base,
                                      onTap: () => context.push(
                                          '/ruleBook/miniAuctionLiteRuleBook'),
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: RuleCard(
                                      shakeTravel: math.max(0.0, gap / 2 - 1),
                                      title1: 'MINI AUCTION',
                                      title2: 'PRO',
                                      isLocked: true,
                                      cardColor: AuctionModePalette.of(
                                          AuctionModeEnum.miniAuctionPro).base,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: gap),
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: RuleCard(
                                      shakeTravel: math.max(0.0, gap / 2 - 1),
                                      title1: 'MEGA AUCTION',
                                      title2: 'LITE',
                                      isLocked: true,
                                      cardColor: AuctionModePalette.of(
                                          AuctionModeEnum.megaAuctionLite).base,
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: RuleCard(
                                      shakeTravel: math.max(0.0, gap / 2 - 1),
                                      title1: 'MEGA AUCTION',
                                      title2: 'PRO',
                                      isLocked: true,
                                      cardColor: AuctionModePalette.of(
                                          AuctionModeEnum.megaAuctionPro).base,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    if (height < 180) {
                      return SingleChildScrollView(
                        child: Center(child: grid(180)),
                      );
                    }
                    return Center(child: grid(height));
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RuleBookHeader extends StatelessWidget {
  const _RuleBookHeader();

  @override
  Widget build(BuildContext context) {
    // I + F: 4px top padding + centered 38px HN2 in 54px row = 12px gap.
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(50.0, constraints.maxWidth * .22);
            return Row(
              children: [
                SizedBox(width: side),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: CustomPaint(
                          painter: _InfoTitlePainter(),
                          child: LayoutBuilder(
                            builder: (context, headerConstraints) {
                              final inset = math.min(
                                32.0, headerConstraints.maxWidth * .13,
                              );
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: inset, vertical: 4,
                                ),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(HomeFunctionalIcons.ruleBook,
                                            color: HomeFunctionalIcons.color, size: 25),
                                        const SizedBox(width: 7),
                                        Text(
                                          'RULE BOOK',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: GoogleFonts.cinzel(
                                            color: AppTheme.borderGold,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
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
                  ),
                ),
                SizedBox(
                  width: side,
                  height: 50,
                  child: Semantics(
                    button: true,
                    label: 'Home',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        playCommonButtonFeedback(CommonButtonFeedback.navigation);
                        context.pop();
                      },
                      child: Center(
                        child: SizedBox.square(
                          dimension: math.min(42.0, side),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.borderGold, width: 1.2,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.home_outlined,
                                size: math.min(32.0, side * 0.76),
                                color: AppTheme.borderGold,
                              ),
                            ),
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
    );
  }
}

class RuleCard extends StatefulWidget {
  final String title1;
  final String title2;
  final bool isLocked;
  final Color cardColor;
  final VoidCallback? onTap;
  final double shakeTravel;

  const RuleCard({
    super.key,
    required this.title1,
    required this.title2,
    required this.isLocked,
    required this.cardColor,
    this.onTap,
    this.shakeTravel = 12,
  });

  @override
  State<RuleCard> createState() => _RuleCardState();
}

class _RuleCardState extends State<RuleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0, end: -12),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -12, end: 10),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 10, end: -8),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -8, end: 6),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 6, end: -3),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -3, end: 0),
        weight: 1,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isLocked) {
      playCommonButtonFeedback(CommonButtonFeedback.unavailable);
      _shakeController.forward(from: 0);
      return;
    }

    final onTap = widget.onTap;
    if (onTap == null) return;
    playCommonButtonFeedback(CommonButtonFeedback.navigation);
    onTap();
  }

  // F: all cards reserve identical natural label dimensions. Hidden
  // references affect layout only, not paint, interaction or semantics.
  Widget _sharedLabel(String label, List<String> references, TextStyle style) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        for (final text in {...references, label})
          Visibility(
            visible: text == label,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: style,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.title1 == 'MINI AUCTION'
        ? (widget.title2 == 'LITE'
        ? AuctionModeEnum.miniAuctionLite : AuctionModeEnum.miniAuctionPro)
        : (widget.title2 == 'LITE'
        ? AuctionModeEnum.megaAuctionLite : AuctionModeEnum.megaAuctionPro);
    final palette = AuctionModePalette.of(mode);
    final accent = palette.accent;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.isLocked || widget.onTap != null ? _handleTap : null,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          // F: preserve the animation curve and duration while reserving
          // at least 2px clearance if adjacent locked cards shake together.
            offset: Offset(
              _shakeAnimation.value *
                  (widget.shakeTravel.clamp(0.0, 12.0) / 12.0),
              0,
            ), child: child),
        child: CustomPaint(
          painter: _HomeTilePainter(widget.cardColor, accent, palette.dark),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 185 ||
                  constraints.maxHeight < 90;
              final iconSize = compact ? 32.0 : 42.0;
              final lockSize = compact ? 15.0 : 20.0;
              final side = compact ? 8.0 : 12.0;

              // A horizontal content layout uses the card's width rather
              // than shrinking a tall column to fit under a lock strip.
              return Stack(
                children: [
                  Positioned.fill(
                    left: side,
                    right: side + lockSize + 4,
                    top: 7,
                    bottom: 7,
                    child: LayoutBuilder(
                      builder: (context, contentConstraints) {
                        final adaptiveIcon = iconSize.clamp(
                          0.0, contentConstraints.maxWidth * .25,
                        ).clamp(0.0, contentConstraints.maxHeight).toDouble();
                        return Row(
                          children: [
                            SizedBox(
                              width: adaptiveIcon,
                              height: adaptiveIcon,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent.withValues(alpha: .08),
                                  border: Border.all(
                                    color: accent.withValues(alpha: .65),
                                  ),
                                ),
                                child: Icon(
                                  Icons.gavel_rounded,
                                  color: accent,
                                  size: adaptiveIcon * .68,
                                ),
                              ),
                            ),
                            SizedBox(width: (compact ? 7.0 : 10.0).clamp(
                              0.0, contentConstraints.maxWidth * .07,
                            ).toDouble()),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _sharedLabel(
                                      widget.title1,
                                      const ['MINI AUCTION', 'MEGA AUCTION'],
                                      GoogleFonts.cinzel(
                                        color: Colors.white,
                                        fontSize: compact ? 14 : 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    _sharedLabel(
                                      widget.title2,
                                      const ['LITE', 'PRO'],
                                      GoogleFonts.russoOne(
                                        color: accent,
                                        fontSize: compact ? 23 : 28,
                                        letterSpacing: 1.6,
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'RULE BOOK',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: GoogleFonts.oxanium(
                                        color: Colors.white70,
                                        fontSize: compact ? 12 : 13,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: .9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  if (widget.isLocked)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Icon(
                        HomeFunctionalIcons.lock,
                        color: HomeFunctionalIcons.color,
                        size: lockSize,
                        semanticLabel: 'Locked rule book',
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GoldenCircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF143551), Color(0xFF040E20)],
    ).createShader(rect));
    final line = Paint()..color = const Color(0xFFD9B76A).withValues(alpha: .16)
      ..style = PaintingStyle.stroke..strokeWidth = .8;
    final node = Paint()..color = const Color(0xFFD9B76A).withValues(alpha: .30);
    canvas.save();
    canvas.clipRect(rect);
    for (final mirror in [false, true]) {
      canvas.save();
      if (mirror) { canvas.translate(size.width, size.height); canvas.rotate(3.141592653589793); }
      for (int i = 0; i < 8; i++) {
        final y = size.height * (i + .5) / 8;
        final x = size.width * (.08 + (i % 4) * .025);
        final end = size.width * (.23 + (i % 3) * .025);
        final dy = size.height * .055;
        canvas.drawPath(Path()..moveTo(0, y)..lineTo(x, y)
          ..lineTo(x + dy, y + dy)..lineTo(end, y + dy), line);
        canvas.drawCircle(Offset(end, y + dy), 2, node);
      }
      canvas.restore();
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _GoldenCircuitPainter oldDelegate) => false;
}

class _HomeTilePainter extends CustomPainter {
  final Color base, accent, dark;
  _HomeTilePainter(this.base, this.accent, this.dark);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const c = 10.0;
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, dark])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, p..strokeWidth = 2);
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.base != base || oldDelegate.accent != accent || oldDelegate.dark != dark;
}

// G/I — approved HN2 header, matching the common screens.
class _InfoTitlePainter extends CustomPainter {
  Color get accent => AppTheme.borderGold;
  static const base = Color(0xFF19466B);
  static const dark = Color(0xFF061C38);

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
  bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) => false;
}
