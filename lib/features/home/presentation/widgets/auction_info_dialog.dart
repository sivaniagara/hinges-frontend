import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../pages/home_screen.dart';

/// Compact auction information pop-up with single-line responsive fitting.
/// Shared by all five Home tiles, with the original approved HN2 heading.
class AuctionInfoDialog extends StatelessWidget {
  final AuctionModeEnum mode;
  // Kept for existing Home callers; locking remains controlled by the tile.
  final bool locked;
  final AuctionModePalette? _specialPalette;

  const AuctionInfoDialog({
    super.key,
    required this.mode,
    this.locked = false,
  }) : _specialPalette = null;

  // W remains pending. Keep the existing mode field for compatibility,
  // but present Play Special's own approved information instead of mode stats.
  // Never add a fifth value to the gameplay AuctionModeEnum.
  const AuctionInfoDialog.playSpecial({
    super.key,
    required AuctionModePalette palette,
    this.locked = false,
  }) : mode = AuctionModeEnum.miniAuctionLite,
        _specialPalette = palette;

  // Shared presentation: all five info pop-ups use the same dialog shell,
  // barrier, padding and outside-touch dismissal.
  static Future<void> show(
      BuildContext context,
      AuctionInfoDialog content,
      ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .7),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: content,
        ),
      ),
    );
  }

  // L: match the exact palette of the corresponding Home Screen tile.
  bool get _isPlaySpecial => _specialPalette != null;
  AuctionModePalette get palette =>
      _specialPalette ?? AuctionModePalette.of(mode);
  Color get accent => palette.accent;

  // K: match the Home Screen auction hammer icon.
  static const IconData _hammerIcon = Icons.gavel_rounded;

  String get title => _isPlaySpecial
      ? 'PLAY SPECIAL'
      : const [
    'MINI AUCTION LITE',
    'MINI AUCTION PRO',
    'MEGA AUCTION LITE',
    'MEGA AUCTION PRO',
  ][mode.index];

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 380,
        height: 212,
        child: CustomPaint(
          painter: _ChampionshipInfoPainter(palette),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                SizedBox(
                  width: 260,
                  height: 34,
                  child: CustomPaint(
                    painter: _InfoTitlePainter(palette),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isPlaySpecial
                                    ? HomeFunctionalIcons.friends : _hammerIcon,
                                size: 20,
                                color: accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                title,
                                maxLines: 1,
                                softWrap: false,
                                style: GoogleFonts.cinzel(
                                  color: accent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // IB2 / F: same compact dimensions for every mode.
                // Fit the entire body within the same available space.
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 340,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isPlaySpecial) ...[
                              _buildBullet(
                                'Create or Join Private Auction Rooms with your Friends',
                              ),
                              _buildBullet(
                                'The Room Creator can choose the Entry Fee',
                              ),
                            ] else ...[
                              _buildRow(
                                Icons.groups_outlined,
                                'PLAYERS',
                                mode.index.isEven ? '5' : '10',
                              ),
                              _buildRow(
                                _hammerIcon,
                                'AUCTION TYPE',
                                mode.index < 2
                                    ? 'PARTIAL SQUAD AUCTION'
                                    : 'FULL SQUAD AUCTION',
                              ),
                              _buildRow(
                                Icons.format_list_numbered,
                                'AUCTION ROUNDS',
                                '5',
                              ),
                              _buildRow(
                                Icons.timer_outlined,
                                'AUCTION DURATION',
                                const [
                                  '8–12 MINUTES',
                                  '16–20 MINUTES',
                                  '20–25 MINUTES',
                                  '30–35 MINUTES',
                                ][mode.index],
                                showDivider: false,
                              ),
                            ],
                          ],
                        ),
                      ),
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

  // F / P: the approved two points wrap naturally and have no full stops.
  // The same row padding, label font and mode accent accompany the points.
  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              softWrap: true,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
      IconData icon,
      String label,
      String value, {
        bool showDivider = true,
      }) {
    // F: reserve equal-width label/value columns and fit each complete
    // string on one line. The outer FittedBox keeps the full panel in bounds.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    style: GoogleFonts.robotoCondensed(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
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
}

// ================= CHAMPIONSHIP INFO CONTAINER =================

class _ChampionshipInfoPainter extends CustomPainter {
  final AuctionModePalette palette;

  const _ChampionshipInfoPainter(this.palette);

  Color get accent => palette.accent;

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
          colors: [palette.base, palette.dark],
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
  bool shouldRepaint(covariant _ChampionshipInfoPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

// ================= HN2 HEADER =================

/// I / L: approved HN2 header with the active auction mode palette.
class _InfoTitlePainter extends CustomPainter {
  final AuctionModePalette palette;

  const _InfoTitlePainter(this.palette);

  Color get accent => palette.accent;
  Color get base => palette.base;
  Color get dark => palette.dark;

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
      ..color = palette.accent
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
  bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) =>
      oldDelegate.palette != palette;
}
