import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';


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
              SizedBox(height: 54, width: double.infinity,
                  child: Stack(children: [
                    Center(child: SizedBox(width: 280, height: 38,
                        child: CustomPaint(painter: _InfoTitlePainter(),
                            child: Center(child: Text('RULE BOOK',
                                style: GoogleFonts.cinzel(color: AppTheme.borderGold,
                                    fontSize: 18, fontWeight: FontWeight.w800)))))),
                    Positioned(right: 5, top: 2,
                        child: GestureDetector(onTap: () => context.pop(),
                            child: const SizedBox(width: 50, height: 50,
                                child: Icon(Icons.home_outlined, size: 50, color: AppTheme.borderGold)))),
                  ])),
              Expanded(child: LayoutBuilder(builder: (context, constraints) {
                return Center(child: SizedBox(
                  width: constraints.maxWidth < 550 ? constraints.maxWidth : 550,
                  height: constraints.maxHeight < 260 ? constraints.maxHeight : 260,
                  child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Column(children: [
                      Expanded(child: Row(children: [
                        Expanded(child: RuleCard(title1: 'MINI AUCTION', title2: 'LITE',
                            isLocked: false, cardColor: const Color(0xFF183B60),
                            onTap: () => context.push('/ruleBook/miniAuctionLiteRuleBook'))),
                        const SizedBox(width: 20),
                        const Expanded(child: RuleCard(title1: 'MINI AUCTION', title2: 'PRO',
                            isLocked: true, cardColor: Color(0xFF123B40))),
                      ])),
                      const SizedBox(height: 20),
                      const Expanded(child: Row(children: [
                        Expanded(child: RuleCard(title1: 'MEGA AUCTION', title2: 'LITE',
                            isLocked: true, cardColor: Color(0xFF40321C))),
                        SizedBox(width: 20),
                        Expanded(child: RuleCard(title1: 'MEGA AUCTION', title2: 'PRO',
                            isLocked: true, cardColor: Color(0xFF34264C))),
                      ])),
                    ]),
                  ),
                ));
              })),
            ]),
          ),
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
    final accent = widget.title1 == 'MINI AUCTION'
        ? (widget.title2 == 'LITE' ? const Color(0xFF84BCE9) : const Color(0xFF62C9BC))
        : (widget.title2 == 'LITE' ? const Color(0xFFD3AE59) : const Color(0xFFC4A0E9));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
            offset: Offset(_shakeAnimation.value, 0), child: child),
        child: CustomPaint(
          painter: _HomeTilePainter(widget.cardColor, accent),
          child: Stack(children: [
            Positioned.fill(left: 12, right: 28, top: 8, bottom: 8,
                child: FittedBox(fit: BoxFit.scaleDown,
                    child: Row(children: [
                      Container(width: 58, height: 58,
                          decoration: BoxDecoration(shape: BoxShape.circle,
                              color: accent.withValues(alpha: .06),
                              border: Border.all(color: accent.withValues(alpha: .65))),
                          child: Icon(Icons.menu_book_outlined, color: accent, size: 38)),
                      const SizedBox(width: 15),
                      Column(mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(widget.title1, style: GoogleFonts.cinzel(color: Colors.white,
                                fontSize: 13, fontWeight: FontWeight.w800)),
                            Text(widget.title2, style: GoogleFonts.rajdhani(color: accent,
                                fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: 2)),
                            Text('RULE BOOK', style: GoogleFonts.rajdhani(color: Colors.white70,
                                fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                          ]),
                    ]))),
            if (widget.isLocked)
              Positioned(top: 7, right: 7,
                  child: Icon(Icons.lock_outline, color: accent, size: 22)),
          ]),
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
  final Color base, accent;
  _HomeTilePainter(this.base, this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const c = 10.0;
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, Color.lerp(base, const Color(0xFF07182D), .45)!])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, p..strokeWidth = 2);
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.base != base || oldDelegate.accent != accent;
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
