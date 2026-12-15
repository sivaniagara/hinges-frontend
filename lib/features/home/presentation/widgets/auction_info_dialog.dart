import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/theme/app_theme.dart';
import '../pages/home_screen.dart';

class AuctionInfoDialog extends StatelessWidget {
  final AuctionModeEnum mode;
  const AuctionInfoDialog({super.key, required this.mode});

  Color get accent => const [
    Color(0xFF84BCE9), Color(0xFF62C9BC),
    Color(0xFFD3AE59), Color(0xFFC4A0E9),
  ][mode.index];

  String get title => const [
    'MINI AUCTION LITE', 'MINI AUCTION PRO',
    'MEGA AUCTION LITE', 'MEGA AUCTION PRO',
  ][mode.index];

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 380,
        child: CustomPaint(
          painter: _ChampionshipInfoPainter(accent),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 290,
                  height: 38,
                  child: CustomPaint(
                    painter: _InfoTitlePainter(),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(title, style: GoogleFonts.cinzel(
                            color: AppTheme.borderGold, fontSize: 17,
                            fontWeight: FontWeight.w800, letterSpacing: 1.2,
                          )),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildRow(Icons.groups_outlined, 'PLAYERS',
                    mode.index.isEven ? '5' : '10'),
                _buildRow(Icons.sports_cricket_outlined, 'AUCTION TYPE',
                    mode.index < 2 ? 'PARTIAL SQUAD AUCTION' : 'FULL SQUAD AUCTION'),
                _buildRow(Icons.format_list_numbered, 'AUCTION ROUNDS', '5'),
                _buildRow(Icons.timer_outlined, 'AUCTION DURATION',
                    const ['8–12 MINUTES', '16–20 MINUTES',
                      '20–25 MINUTES', '30–35 MINUTES'][mode.index],
                    showDivider: false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value,
      {bool showDivider = true}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          child: Row(children: [
            SizedBox(width: 20, height: 20,
                child: Icon(icon, size: 18, color: accent)),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: GoogleFonts.rajdhani(
                color: Colors.white, fontSize: 13,
                fontWeight: FontWeight.w700, letterSpacing: 0.8))),
            const SizedBox(width: 12),
            Expanded(child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(fit: BoxFit.scaleDown,
                  child: Text(value, style: GoogleFonts.robotoCondensed(
                      color: accent, fontSize: 13,
                      fontWeight: FontWeight.w700, letterSpacing: 0.5))),
            )),
          ]),
        ),
        if (showDivider) Divider(color: accent.withValues(alpha: 0.25),
            thickness: 0.7, height: 1),
      ],
    );
  }
}

class _ChampionshipInfoPainter extends CustomPainter {
  final Color accent;
  _ChampionshipInfoPainter(this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const cut = 14.0;
    final path = Path()..moveTo(cut, 1)..lineTo(w-cut, 1)..lineTo(w-1, cut)
      ..lineTo(w-1, h-cut)..lineTo(w-cut, h-1)..lineTo(cut, h-1)
      ..lineTo(1, h-cut)..lineTo(1, cut)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [const Color(0xFF07182D).withValues(alpha: 0.88),
        const Color(0xFF07182D).withValues(alpha: 0.72)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [accent.withValues(alpha: 0.12), accent.withValues(alpha: 0.015)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2);
    final corners = Path()
      ..moveTo(6,35)..lineTo(6,17)..lineTo(17,6)..lineTo(35,6)
      ..moveTo(w-35,6)..lineTo(w-17,6)..lineTo(w-6,17)..lineTo(w-6,35)
      ..moveTo(6,h-35)..lineTo(6,h-17)..lineTo(17,h-6)..lineTo(35,h-6)
      ..moveTo(w-35,h-6)..lineTo(w-17,h-6)..lineTo(w-6,h-17)..lineTo(w-6,h-35);
    canvas.drawPath(corners, Paint()..color = accent..style = PaintingStyle.stroke
      ..strokeWidth = 2.2..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant _ChampionshipInfoPainter oldDelegate) => oldDelegate.accent != accent;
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
