import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show HomeFunctionalIcons;
import '../../../../core/utils/app_images.dart';
import '../../domain/entities/user_data_entity.dart';

class ShopScreen extends StatelessWidget {
  final UserDataEntity userData;
  const ShopScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) => AdaptiveStatusBar(
    color: Theme.of(context).colorScheme.surface,
    child: CustomPaint(
      painter: _GoldenCircuitPainter(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: Column(children: [
          // SH1 / X + Y: shared Shop icon, balanced header and Home action.
          SizedBox(
            height: 54,
            child: Row(
              children: [
                const SizedBox(width: 55),
                const Expanded(
                  child: Center(
                    child: _ProfileHeading('SHOP', royal: true),
                  ),
                ),
                SizedBox(
                  width: 55,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.pop(),
                      child: const SizedBox(
                        width: 50, height: 50,
                        child: Icon(Icons.home_outlined, size: 50,
                            color: AppTheme.borderGold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _ProfileHeading('BUY COINS'),
          const SizedBox(height: 10),
          Expanded(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 524,
                  height: 180,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 22,
                    children: [
                      Expanded(child: ShopItemCard(price: '10', coins: '500', image: AppImages.coinsIcon, locked: true)),
                      Expanded(child: ShopItemCard(price: '50', coins: '2,500', image: AppImages.coinsIcon, locked: true)),
                      Expanded(child: ShopItemCard(price: '99', coins: '10,000', image: AppImages.coinsIcon, locked: true)),
                    ],
                  ),
                ),
              ),
            ),
          )),
        ])),
      ),
    ),
  );
}

class ShopItemCard extends StatefulWidget {
  final String price;
  final String coins;
  final String image;
  final bool locked;
  final VoidCallback? onTap;

  const ShopItemCard({
    super.key,
    required this.price,
    required this.coins,
    required this.image,
    this.locked = false,
    this.onTap,
  });

  @override
  State<ShopItemCard> createState() => _ShopItemCardState();
}

class _ShopItemCardState extends State<ShopItemCard>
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
    // Damped oscillation: a few back-and-forth wiggles that settle down.
    _shakeAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -10, end: 8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -6, end: 4), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 4, end: -2), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -2, end: 0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.locked) {
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tier = widget.price == '10' ? 0 : widget.price == '50' ? 1 : 2;
    final base = const [Color(0xFF30251E), Color(0xFF293746), Color(0xFF40321C)][tier];
    final accent = const [Color(0xFFCD956C), Color(0xFFC5D1E0), Color(0xFFEAC45E)][tier];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
            offset: Offset(_shakeAnimation.value, 0), child: child),
        child: CustomPaint(
          painter: _HomeTilePainter(base, accent),
          child: Stack(children: [
            Positioned.fill(top: 30, bottom: 10, left: 10, right: 10,
                child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 130,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    // Single IBL coin; no stack or pedestal.
                    // Keep the original coin footprint and 46 px diameter.
                    const SizedBox(
                      width: 76,
                      height: 54,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: 46,
                          height: 46,
                          child: CustomPaint(painter: _ProfileCoinPainter()),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(widget.coins, maxLines: 1, softWrap: false,
                          style: GoogleFonts.robotoCondensed(
                            color: accent, fontSize: 27,
                            fontWeight: FontWeight.w700,
                          )),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('COINS', maxLines: 1, softWrap: false,
                          style: GoogleFonts.rajdhani(color: Colors.white,
                              fontSize: 12, fontWeight: FontWeight.w700,
                              letterSpacing: 2)),
                    ),
                    Divider(color: accent.withValues(alpha: .45), height: 14),
                    Container(height: 34, width: 120, alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0xFF07182D), borderRadius: BorderRadius.circular(4), border: Border.all(color: accent)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('₹${widget.price}', maxLines: 1, softWrap: false,
                                style: GoogleFonts.robotoCondensed(
                                  color: accent, fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                )),
                          ),
                        )),
                  ]),
                ))),
            if (widget.locked) Positioned(top: 7, right: 7,
                child: Icon(HomeFunctionalIcons.lock, size: 22, color: HomeFunctionalIcons.color,
                    semanticLabel: 'Locked coin package')),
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

class _ProfileHeading extends StatelessWidget {
  final String title;
  final bool royal;
  const _ProfileHeading(this.title, {this.royal = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: royal ? 280 : 260,
      height: royal ? 38 : 28,
      child: CustomPaint(
        painter: royal ? _InfoTitlePainter() : _HomeBannerPainter(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (royal && title == 'SHOP') ...[
                    Icon(HomeFunctionalIcons.shop,
                        color: HomeFunctionalIcons.color, size: 24),
                    const SizedBox(width: 7),
                  ],
                  Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: royal
                        ? GoogleFonts.cinzel(fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.borderGold)
                        : GoogleFonts.orbitron(fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.borderGold, letterSpacing: 1),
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

class _ProfileCoinPainter extends CustomPainter {
  const _ProfileCoinPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    canvas.drawCircle(center, r, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE7A3), Color(0xFFD6A63F), Color(0xFF9A6B20)]).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFF8D988)..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawCircle(center, r * .76, Paint()..color = const Color(0xFF936A24)..style = PaintingStyle.stroke..strokeWidth = .8);
    final text = TextPainter(text: TextSpan(text: 'IBL', style: GoogleFonts.robotoCondensed(fontSize: size.width * .31, fontWeight: FontWeight.w900, color: const Color(0xFF72501B))), textDirection: TextDirection.ltr)..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
  @override
  bool shouldRepaint(covariant _ProfileCoinPainter oldDelegate) => false;
}

class _HomeBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(24, 2)..lineTo(w-8, 2)..lineTo(w-24, h-2)..lineTo(8, h-2)..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF103D60));
    final p = Paint()..color = const Color(0xFFD9B76A)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawPath(path, p);
    canvas.drawLine(const Offset(15, 2), Offset(0, h-2), p..strokeWidth = 2);
    canvas.drawLine(Offset(w, 2), Offset(w-15, h-2), p);
  }
  @override
  bool shouldRepaint(covariant _HomeBannerPainter oldDelegate) => false;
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
