import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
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
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: Row(
        children: [
          const SizedBox(width: 56),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: CustomPaint(
                    painter: _InfoTitlePainter(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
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
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: Padding(
              padding: const EdgeInsets.only(right: 5),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.pop(),
                child: const SizedBox(
                  width: 50,
                  height: 50,
                  child: Icon(Icons.home_outlined,
                      size: 50, color: AppTheme.borderGold),
                ),
              ),
            ),
          ),
        ],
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

  const RuleCard({
    super.key,
    required this.title1,
    required this.title2,
    required this.isLocked,
    required this.cardColor,
    this.onTap,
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
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0);
      return;
    }

    widget.onTap?.call();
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
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
            offset: Offset(_shakeAnimation.value, 0), child: child),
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
                                    Text(
                                      widget.title1,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: GoogleFonts.cinzel(
                                        color: Colors.white,
                                        fontSize: compact ? 14 : 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.title2,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: GoogleFonts.rajdhani(
                                        color: accent,
                                        fontSize: compact ? 23 : 28,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.6,
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'RULE BOOK',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: GoogleFonts.rajdhani(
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

class _InfoTitlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outer = Path()..moveTo(1,h/2)..lineTo(17,1)..lineTo(w-17,1)
      ..lineTo(w-1,h/2)..lineTo(w-17,h-1)..lineTo(17,h-1)..close();
    canvas.drawPath(outer, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF19466B), Color(0xFF061C38)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(outer, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final inner = Path()..moveTo(8,h/2)..lineTo(21,5)..lineTo(w-21,5)
      ..lineTo(w-8,h/2)..lineTo(w-21,h-5)..lineTo(21,h-5)..close();
    canvas.drawPath(inner, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 0.6);
    for (final x in [25.0,w-25]) {
      final y = h/2;
      canvas.drawPath(Path()..moveTo(x,y-4)..lineTo(x+4,y)..lineTo(x,y+4)
        ..lineTo(x-4,y)..close(), Paint()..color = AppTheme.borderGold);
    }
  }
  @override
  bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) => false;
}
