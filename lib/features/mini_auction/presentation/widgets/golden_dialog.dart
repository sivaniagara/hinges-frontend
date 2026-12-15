import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/theme/app_theme.dart';
import 'package:hinges_frontend/core/utils/app_images.dart';
import '../pages/mini_auction_screen.dart';

class GoldenDialog extends StatelessWidget {
  final MiniAuctionItem miniAuctionItem;

  const GoldenDialog({
    super.key,
    required this.miniAuctionItem,
  });

  Color get accent => const [
    Color(0xFFCD956C),
    Color(0xFFC5D1E0),
    Color(0xFFEAC45E),
    Color(0xFFA5DDEB),
  ][miniAuctionItem.miniAuctionLiteModeEnum.index];

  String get difficulty => const [
    'BEGINNER',
    'ADVANCED',
    'EXPERT',
    'MASTER',
  ][miniAuctionItem.miniAuctionLiteModeEnum.index];

  String get strategy => const [
    'BALANCED',
    'TACTICAL',
    'DYNAMIC',
    'MASTERMIND',
  ][miniAuctionItem.miniAuctionLiteModeEnum.index];

  String get auctionSequence => const [
    'Fixed player categories and fixed player order in every auction.',
    'Fixed player categories and random player order in every auction.',
    'Random player categories and random player order in every auction.',
    'Random player categories and random player order with random list order in every auction.',
  ][miniAuctionItem.miniAuctionLiteModeEnum.index];

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 350,
        child: CustomPaint(
          painter: _ChampionshipInfoPainter(accent),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 9, 18, 11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // C1 ROOM TITLE
                SizedBox(
                  width: 250,
                  height: 34,
                  child: CustomPaint(
                    painter: _InfoTitlePainter(),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${miniAuctionItem.name.toUpperCase()} ROOM',
                            style: GoogleFonts.cinzel(
                              color: AppTheme.borderGold,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ENTRY FEE
                _buildRow(
                  'ENTRY FEE',
                  _coinValue(miniAuctionItem.fee),
                  leading: const CustomPaint(painter: _IBLCoinPainter()),
                ),

                // FIRST PRIZE
                _buildRow(
                  'FIRST PRIZE',
                  _coinValue(miniAuctionItem.firstPrize),
                  image: AppImages.firstPrize,
                ),

                // SECOND PRIZE
                _buildRow(
                  'SECOND PRIZE',
                  _coinValue(miniAuctionItem.secondPrize),
                  image: AppImages.secondPrize,
                ),

                // THIRD PRIZE
                _buildRow(
                  'THIRD PRIZE',
                  _coinValue(miniAuctionItem.thirdPrize),
                  image: AppImages.thirdPrize,
                ),

                // DIFFICULTY
                _buildRow(
                  'DIFFICULTY',
                  _difficultyValue(),
                  icon: Icons.star_outline_rounded,
                ),

                // STRATEGY
                _buildRow(
                  'STRATEGY',
                  _textValue(strategy),
                  icon: Icons.psychology_outlined,
                ),

                const SizedBox(height: 3),

                // AUCTION SEQUENCE
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.format_list_numbered,
                            color: accent,
                            size: 16,
                          ),

                          const SizedBox(width: 10),

                          Text(
                            'AUCTION SEQUENCE',
                            style: GoogleFonts.rajdhani(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Text(
                        auctionSequence,
                        style: GoogleFonts.exo2(
                          color: AppTheme.borderGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 7),

                // QUALIFICATION NOTE
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.07),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.3),
                      width: 0.7,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'ONLY QUALIFIED USERS ARE ELIGIBLE FOR PRIZE REWARDS',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      color: AppTheme.borderGold,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // LEFT AND RIGHT SIDE CONTEXT
  Widget _buildRow(
      String title,
      Widget value, {
        IconData? icon,
        Widget? leading,
        String? image,
        bool showDivider = true,
      }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 5,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: leading ?? (image != null
                    ? Image.asset(
                  image,
                  fit: BoxFit.contain,
                )
                    : Icon(
                  icon,
                  color: accent,
                  size: 16,
                )),
              ),

              const SizedBox(width: 8),

              // LEFT SIDE FONT
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.rajdhani(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // RIGHT SIDE VALUE
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: value,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (showDivider)
          Divider(
            color: accent.withValues(alpha: 0.25),
            thickness: 0.7,
            height: 1,
          ),
      ],
    );
  }

  // DIFFICULTY STARS
  Widget _difficultyValue() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (
      int i = 0;
      i < miniAuctionItem.miniAuctionLiteModeEnum.index + 1;
      i++
      )
        Icon(
          Icons.star,
          color: AppTheme.borderGold,
          size: 11,
        ),

      const SizedBox(width: 5),

      _textValue(difficulty),
    ],
  );

  // RIGHT SIDE COIN FONT
  Widget _coinValue(int amount) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(width: 14, height: 14, child: CustomPaint(painter: _IBLCoinPainter())),

      const SizedBox(width: 6),

      Text(
        '$amount COINS',
        style: GoogleFonts.robotoCondensed(
          color: AppTheme.borderGold,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    ],
  );

  // RIGHT SIDE DIFFICULTY AND STRATEGY FONT
  Widget _textValue(String value) => Text(
    value,
    style: GoogleFonts.robotoCondensed(
      color: AppTheme.borderGold,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  );
}

// CHAMPIONSHIP INFO BOX PAINTER
class _ChampionshipInfoPainter extends CustomPainter {
  final Color accent;

  _ChampionshipInfoPainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const cut = 14.0;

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
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF07182D).withValues(alpha: 0.88),
            const Color(0xFF07182D).withValues(alpha: 0.72),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.12),
            accent.withValues(alpha: 0.015),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final corners = Path()
      ..moveTo(6, 35)
      ..lineTo(6, 17)
      ..lineTo(17, 6)
      ..lineTo(35, 6)
      ..moveTo(w - 35, 6)
      ..lineTo(w - 17, 6)
      ..lineTo(w - 6, 17)
      ..lineTo(w - 6, 35)
      ..moveTo(6, h - 35)
      ..lineTo(6, h - 17)
      ..lineTo(17, h - 6)
      ..lineTo(35, h - 6)
      ..moveTo(w - 35, h - 6)
      ..lineTo(w - 17, h - 6)
      ..lineTo(w - 6, h - 17)
      ..lineTo(w - 6, h - 35);

    canvas.drawPath(
      corners,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(
      covariant _ChampionshipInfoPainter oldDelegate,
      ) =>
      oldDelegate.accent != accent;
}

// C1 TITLE PAINTER
class _InfoTitlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outer = Path()
      ..moveTo(1, h / 2)
      ..lineTo(17, 1)
      ..lineTo(w - 17, 1)
      ..lineTo(w - 1, h / 2)
      ..lineTo(w - 17, h - 1)
      ..lineTo(17, h - 1)
      ..close();

    canvas.drawPath(
      outer,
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
      outer,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final inner = Path()
      ..moveTo(8, h / 2)
      ..lineTo(21, 5)
      ..lineTo(w - 21, 5)
      ..lineTo(w - 8, h / 2)
      ..lineTo(w - 21, h - 5)
      ..lineTo(21, h - 5)
      ..close();

    canvas.drawPath(
      inner,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );

    for (final x in [25.0, w - 25]) {
      final y = h / 2;

      canvas.drawPath(
        Path()
          ..moveTo(x, y - 4)
          ..lineTo(x + 4, y)
          ..lineTo(x, y + 4)
          ..lineTo(x - 4, y)
          ..close(),
        Paint()..color = AppTheme.borderGold,
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _InfoTitlePainter oldDelegate,
      ) =>
      false;
}


class _IBLCoinPainter extends CustomPainter {
  const _IBLCoinPainter();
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
  bool shouldRepaint(covariant _IBLCoinPainter oldDelegate) => false;
}
