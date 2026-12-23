import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/theme/app_theme.dart';
import 'package:hinges_frontend/core/utils/app_images.dart';
import '../pages/mini_auction_screen_lite.dart';
import '../../../home/presentation/pages/home_screen.dart';

class GoldenDialog extends StatelessWidget {
  final MiniAuctionItem miniAuctionItem;

  const GoldenDialog({
    super.key,
    required this.miniAuctionItem,
  });

  Color get accent => const [
    Color(0xFFC99562),
    Color(0xFFC4CDD8),
    Color(0xFFE7BB50),
    Color(0xFFA9D7F2),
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
    'Player categories and player order are fixed in every auction.',
    'Player categories are fixed, and player order is random in every auction.',
    'Player categories and player order are random in every auction.',
    'Player categories, player order and list order are random in every auction.',
  ][miniAuctionItem.miniAuctionLiteModeEnum.index];

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: RoomInfoPanelPainter(accent),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 352,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // GD1 / I: HN2 header with the matching room accent.
                SizedBox(
                  width: 280,
                  height: 34,
                  child: CustomPaint(
                    painter: RoomInfoHeaderPainter(accent),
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
                              color: accent,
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
                  leading: const CustomPaint(painter: MiniAuctionLiteCoinPainter()),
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
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      SizedBox(
                        width: double.infinity,
                        height: 30,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: 342,
                            child: Text(
                              auctionSequence,
                              softWrap: true,
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ),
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
                    'Only Qualified users are eligible for prizes.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppTheme.borderGold,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  height: 20,
                  child: Row(
                    children: [
                      Icon(
                        miniAuctionItem.locked
                            ? HomeFunctionalIcons.lock
                            : Icons.check_circle_outline,
                        color: accent,
                        size: 15,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _roomAvailability,
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Q: report the existing unlock rule only; never unlock a room here.
  String get _roomAvailability {
    if (!miniAuctionItem.locked) return 'Room unlocked';
    final previousRoom = switch (miniAuctionItem.miniAuctionLiteModeEnum) {
      MiniAuctionLiteModeEnum.classic => null,
      MiniAuctionLiteModeEnum.premium => 'Classic',
      MiniAuctionLiteModeEnum.elite => 'Premium',
      MiniAuctionLiteModeEnum.royal => 'Elite',
    };
    return previousRoom == null
        ? 'Room locked'
        : 'Play 50 auctions in the $previousRoom Room to unlock.';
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
            vertical: 4,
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
                  style: GoogleFonts.montserrat(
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
      const SizedBox(width: 14, height: 14, child: CustomPaint(painter: MiniAuctionLiteCoinPainter())),

      const SizedBox(width: 6),

      Text(
        '${formatRoomCoins(amount)} COINS',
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
    style: GoogleFonts.oxanium(
      color: accent,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  );
}

// CHAMPIONSHIP INFO BOX PAINTER
class RoomInfoPanelPainter extends CustomPainter {
  final Color accent;

  const RoomInfoPanelPainter(this.accent);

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
      covariant RoomInfoPanelPainter oldDelegate,
      ) =>
      oldDelegate.accent != accent;
}

// Approved HN2 header geometry.
class RoomInfoHeaderPainter extends CustomPainter {
  final Color accent;

  const RoomInfoHeaderPainter(this.accent);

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

    // Slim upper and lower inset rails.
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
      ..color = accent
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
  bool shouldRepaint(covariant RoomInfoHeaderPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

/// Q: presentation-only formatting; do not change numeric amounts.
String formatRoomCoins(int amount) => amount.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',',
);
