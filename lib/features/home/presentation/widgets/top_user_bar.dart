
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

  const TopUserBar({
    super.key,
    required this.loading,
    required this.userData,
    required this.onAddTap,
    this.currencyBarKey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 10),

        // PROFILE
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (userData != null) {
              playSoundFromList(8);
              context.push('/profile');
            }
          },
          child: _ProfileCard(
            loading: loading,
            name: userData?.userName ?? 'USER',
          ),
        ),

        const SizedBox(width: 20),

        // CURRENCY BAR
        KeyedSubtree(
          key: currencyBarKey,
          child: _ChampionshipCurrencyBar(
            value: userData?.coinWon ?? 0,
            onAddTap: onAddTap,
          ),
        ),
      ],
    );
  }
}

// ================= PROFILE CARD =================

class _ProfileCard extends StatelessWidget {
  final bool loading;
  final String name;

  const _ProfileCard({
    required this.loading,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // GOLD PROFILE ICON
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF174365),
                Color(0xFF07182D),
              ],
            ),
            border: Border.all(
              color: AppTheme.borderGold,
              width: 1.3,
            ),
          ),
          child: Icon(
            Icons.person_rounded,
            color: AppTheme.borderGold,
            size: 27,
          ),
        ),

        const SizedBox(width: 8),

        // USERNAME
        Text(
          loading ? '...' : name.toUpperCase(),
          style: GoogleFonts.rajdhani(
            color: AppTheme.borderGold,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ================= CURRENCY BAR =================

class _ChampionshipCurrencyBar extends StatelessWidget {
  final int value;
  final VoidCallback? onAddTap;

  const _ChampionshipCurrencyBar({
    required this.value,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CurrencyBorderPainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // CUSTOM IBL GOLD COIN
            const SizedBox(
              width: 24,
              height: 24,
              child: CustomPaint(
                painter: _IBLCoinPainter(),
              ),
            ),

            const SizedBox(width: 7),

            // AVAILABLE COINS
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

            // ADD COINS BUTTON
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAddTap,
              child: SizedBox(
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
            ),
          ],
        ),
      ),
    );
  }
}

// ================= CURRENCY BORDER =================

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
          colors: [
            Color(0xFF123B60),
            Color(0xFF07182D),
          ],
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
  bool shouldRepaint(
      covariant _CurrencyBorderPainter oldDelegate,
      ) =>
      false;
}

// ================= CUSTOM IBL COIN =================

class _IBLCoinPainter extends CustomPainter {
  const _IBLCoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = size.shortestSide / 2 - 1;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    // OUTER METALLIC GOLD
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

    // OUTER HIGHLIGHT
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF8D988)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // INNER COIN BORDER
    canvas.drawCircle(
      center,
      radius * 0.76,
      Paint()
        ..color = const Color(0xFF936A24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // IBL LETTERING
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
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(
      covariant _IBLCoinPainter oldDelegate,
      ) =>
      false;
}
