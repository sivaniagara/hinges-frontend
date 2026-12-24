import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette;

class PlaySpecialLayout extends StatelessWidget {
  final String title;
  final String? room;
  final Widget content;
  const PlaySpecialLayout({super.key, required this.title, required this.room, required this.content});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 50),
                    const SizedBox(width: 6),
                    Expanded(child: Align(
                      alignment: Alignment.topCenter,
                      child: room == null ? _RoomTitle(title) : _ModeRibbon(room: room!),
                    )),
                    const SizedBox(width: 6),
                    // Reuse existing navigation and do not double its feedback.
                    SizedBox.square(
                      dimension: 50,
                      child: Center(child: FittedBox(
                        fit: BoxFit.scaleDown, child: BackIcon(),
                      )),
                    ),
                  ],
                ),
                if (room != null) ...[
                  const SizedBox(height: 8),
                  _RoomTitle(title),
                ],
                const SizedBox(height: 14),
                content,
              ],
            ),
          ),
        ),
      );
    }),
  );
}

/// Existing background: upright, staggered IBL logos (unchanged).
class PlaySpecialBackground extends StatelessWidget {
  const PlaySpecialBackground({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => Opacity(
          opacity: 0.06,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (int row = 0;
                  row <= (constraints.maxHeight / 90).ceil();
                  row++)
                for (int col = -1;
                    col <= (constraints.maxWidth / 110).ceil();
                    col++)
                  Positioned(
                    left: col * 110.0 + (row.isOdd ? 55 : 0) + 15,
                    top: row * 90.0 + 10,
                    child: Image.asset(
                      AppImages.indianBiddingLeague,
                      width: 55,
                      height: 55,
                      fit: BoxFit.contain,
                    ),
                  ),
            ],
          ),
        ),
      );
}

class _RoomTitle extends StatelessWidget {
  final String text;
  const _RoomTitle(this.text);

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _C1Painter(),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: GoogleFonts.cinzel(
          fontSize: 23, fontWeight: FontWeight.w800,
          color: const Color(0xFFF4D58B),
        )),
      ),
    ),
  );
}

class _C1Painter extends CustomPainter {
  const _C1Painter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 44 || h < 12) return;

    Path outline(double inset) => Path()
      ..moveTo(17 + inset, inset)
      ..lineTo(w - 17 - inset, inset)
      ..lineTo(w - inset, h / 2)
      ..lineTo(w - 17 - inset, h - inset)
      ..lineTo(17 + inset, h - inset)
      ..lineTo(inset, h / 2)
      ..close();

    final gold = Paint()
      ..color = const Color(0xFFD9B76A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    canvas.drawPath(
      outline(1),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF19466B), Color(0xFF061C38)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(outline(1), gold);
    canvas.drawPath(outline(5), gold..strokeWidth = .7);

    for (final x in [25.0, w - 25]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, h / 2 - 5)
          ..lineTo(x + 5, h / 2)
          ..lineTo(x, h / 2 + 5)
          ..lineTo(x - 5, h / 2)
          ..close(),
        Paint()..color = const Color(0xFFF4D58B),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _C1Painter oldDelegate) => false;
}

class _ModeRibbon extends StatelessWidget {
  final String room;
  const _ModeRibbon({required this.room});

  @override
  Widget build(BuildContext context) {
    final mal = AuctionModePalette.of(AuctionModeEnum.miniAuctionLite);
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(top: 5, bottom: 5,
          child: CustomPaint(painter: _RibbonPainter())),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [const Color(0xFF123451),
                  Color.lerp(const Color(0xFF123451), mal.base, .20)!],
              ),
              border: Border.all(color: const Color(0xFFD9B76A), width: 1.5),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('MINI AUCTION LITE', style: GoogleFonts.cinzel(
                      fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.borderGold)),
                    Text('$room ROOM', style: GoogleFonts.robotoCondensed(
                      fontSize: 15, fontWeight: FontWeight.w600,
                      letterSpacing: 2, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 30 || h < 4) return;

    final path = Path()
      ..moveTo(1, 1)
      ..lineTo(w - 1, 1)
      ..lineTo(w - 14, h / 2)
      ..lineTo(w - 1, h - 1)
      ..lineTo(1, h - 1)
      ..lineTo(14, h / 2)
      ..close();

    canvas.drawPath(path, Paint()..color = const Color(0xFF9A702D));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE8C879)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) => false;
}

class PlaySpecialAngularPainter extends CustomPainter {
  final Color fill, edge;

  const PlaySpecialAngularPainter(this.fill, this.edge);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 24 || h < 24) return;

    final path = Path()
      ..moveTo(12, 1)
      ..lineTo(w - 12, 1)
      ..lineTo(w - 1, 12)
      ..lineTo(w - 1, h - 12)
      ..lineTo(w - 12, h - 1)
      ..lineTo(12, h - 1)
      ..lineTo(1, h - 12)
      ..lineTo(1, 12)
      ..close();

    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant PlaySpecialAngularPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.edge != edge;
}

class PlaySpecialTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final double width, height;
  final VoidCallback onTap;

  const PlaySpecialTile({
    super.key,
    required this.label,
    required this.icon,
    required this.accent,
    required this.width,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: PlaySpecialAngularPainter(const Color(0xFF123451), accent),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF07182D),
                            border: Border.all(color: accent, width: 1.3),
                          ),
                          child: Icon(icon, size: 48, color: accent),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          label,
                          style: GoogleFonts.oxanium(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: accent,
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
      );
}

