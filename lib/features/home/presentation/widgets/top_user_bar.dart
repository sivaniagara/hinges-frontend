import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/utils/so_loud.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_data_entity.dart';

class TopUserBar extends StatelessWidget {
  final bool loading;
  final UserDataEntity? userData;
  final void Function()? onAddTap;
  final GlobalKey? currencyBarKey;
  final GlobalKey? coinIconKey;

  const TopUserBar({
    super.key,
    required this.loading,
    required this.userData,
    required this.onAddTap,
    this.currencyBarKey,
    this.coinIconKey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 10),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: userData == null ? null : () {
            playCommonButtonFeedback(CommonButtonFeedback.navigation);
            context.push('/profile');
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: _ProfileCard(
              loading: loading,
              name: userData?.userName ?? 'USER',
            ),
          ),
        ),
        const SizedBox(width: 20),
        KeyedSubtree(
          key: currencyBarKey,
          child: _ChampionshipCurrencyBar(
            value: userData?.coinWon ?? 0,
            onAddTap: onAddTap,
            coinIconKey: coinIconKey,
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final bool loading;
  final String name;

  const _ProfileCard({required this.loading, required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF174365), Color(0xFF07182D)],
            ),
            border: Border.all(color: AppTheme.borderGold, width: 1.3),
          ),
          child: Icon(
            Icons.person_rounded,
            color: AppTheme.borderGold,
            size: 27,
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: Text(
            loading ? '...' : name.toUpperCase(),
            softWrap: true,
            style: GoogleFonts.oxanium(
              color: AppTheme.borderGold,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChampionshipCurrencyBar extends StatelessWidget {
  final int value;
  final VoidCallback? onAddTap;
  final GlobalKey? coinIconKey;

  const _ChampionshipCurrencyBar({
    required this.value,
    required this.onAddTap,
    this.coinIconKey,
  });

  @override
  Widget build(BuildContext context) {
    // Y: enlarge the tappable area without resizing the painted currency bar.
    // V: the onAddTap callback in HomeScreen owns the feedback (one call).
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CustomPaint(
            painter: _CurrencyBorderPainter(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // CS3: exact destination, not the whole currency bar.
                  SizedBox(
                    key: coinIconKey,
                    width: 24,
                    height: 24,
                    child: const CustomPaint(painter: _IBLCoinPainter()),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    value.toString(),
                    style: GoogleFonts.robotoCondensed(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 26,
                    height: 28,
                    child: Center(
                      child: Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppTheme.borderGold,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onAddTap != null)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Semantics(
              button: true,
              label: 'Add coins',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onAddTap,
                child: const SizedBox(width: 44),
              ),
            ),
          ),
      ],
    );
  }
}

class _CurrencyBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const cut = 7.0;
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
          colors: [Color(0xFF123B60), Color(0xFF07182D)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _CurrencyBorderPainter oldDelegate) => false;
}

class _IBLCoinPainter extends CustomPainter {
  const _IBLCoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 1;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE7A3),
            Color(0xFFD6A63F),
            Color(0xFF9A6B20),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF8D988)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      center,
      radius * 0.76,
      Paint()
        ..color = const Color(0xFF936A24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'IBL',
        style: GoogleFonts.robotoCondensed(
          color: const Color(0xFF72501B),
          fontSize: size.width * 0.31,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );
    textPainter.dispose();
  }

  @override
  bool shouldRepaint(covariant _IBLCoinPainter oldDelegate) => false;
}
