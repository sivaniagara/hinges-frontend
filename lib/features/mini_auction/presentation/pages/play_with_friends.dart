import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import 'mini_auction_screen.dart';
import '../../../../core/utils/so_loud.dart';

class PlayWithFriends extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const PlayWithFriends({super.key, required this.mode});
  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(color: Theme.of(context).colorScheme.surface,
        child: Scaffold(backgroundColor: const Color(0xFF07182D),
            body: Stack(children: [
              const Positioned.fill(child: _RoomBackground()),
              Positioned.fill(child: Center(child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 8),
                child: FittedBox(fit: BoxFit.scaleDown, child: Column(
                  mainAxisSize: MainAxisSize.min, spacing: 10, children: [
                  const _RoomTitle('PLAY WITH FRIENDS'),
                  _ModeRibbon(room: mode.miniAuctionItem.name.toUpperCase()),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    _RoomTile(label: 'CREATE ROOM', icon: Icons.add_circle_outline, accent: const Color(0xFFD9B76A), onTap: () {
                      playSoundFromList(8); context.push('/createRoom', extra: mode);
                    }),
                    const SizedBox(width: 26),
                    _RoomTile(label: 'JOIN ROOM', icon: Icons.login, accent: const Color(0xFF84BCE9), onTap: () {
                      playSoundFromList(8); context.push('/joinRoom', extra: mode);
                    }),
                  ]),
                ],
                )),
              ))),
              Positioned(top: 0, right: 0, child: BackIcon()),
            ])));
  }
}


// D background: upright staggered IBL logos.
class _RoomBackground extends StatelessWidget {
  const _RoomBackground();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Opacity(
      opacity: 0.06,
      child: Stack(children: [
        for (int row = 0; row <= (constraints.maxHeight / 90).ceil(); row++)
          for (int col = -1; col <= (constraints.maxWidth / 110).ceil(); col++)
            Positioned(left: col * 110.0 + (row.isOdd ? 55 : 0) + 15,
                top: row * 90.0 + 10,
                child: Image.asset(AppImages.indianBiddingLeague,
                    width: 55, height: 55, fit: BoxFit.contain)),
      ]),
    ),
  );
}

class _RoomTitle extends StatelessWidget {
  final String text;
  const _RoomTitle(this.text);
  @override
  Widget build(BuildContext context) => SizedBox(width: 444, height: 46,
      child: CustomPaint(painter: const _C1Painter(), child: Center(
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(text,
                  style: GoogleFonts.cinzel(fontSize: 23, fontWeight: FontWeight.w800,
                      color: const Color(0xFFF4D58B))))))));
}
class _C1Painter extends CustomPainter {
  const _C1Painter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Path outline(double inset) => Path()..moveTo(17 + inset, inset)
      ..lineTo(w - 17 - inset, inset)..lineTo(w - inset, h / 2)
      ..lineTo(w - 17 - inset, h - inset)..lineTo(17 + inset, h - inset)
      ..lineTo(inset, h / 2)..close();
    final gold = Paint()..color = const Color(0xFFD9B76A)
      ..style = PaintingStyle.stroke..strokeWidth = 1.7;
    canvas.drawPath(outline(1), Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF19466B), Color(0xFF061C38)]).createShader(Offset.zero & size));
    canvas.drawPath(outline(1), gold);
    canvas.drawPath(outline(5), gold..strokeWidth = .7);
    for (final x in [25.0, w - 25]) {
      canvas.drawPath(Path()..moveTo(x, h / 2 - 5)..lineTo(x + 5, h / 2)
        ..lineTo(x, h / 2 + 5)..lineTo(x - 5, h / 2)..close(),
          Paint()..color = const Color(0xFFF4D58B));
    }
  }
  @override
  bool shouldRepaint(covariant _C1Painter oldDelegate) => false;
}
class _ModeRibbon extends StatelessWidget {
  final String room;
  const _ModeRibbon({required this.room});
  @override
  Widget build(BuildContext context) => SizedBox(width: 292, height: 64,
      child: Stack(alignment: Alignment.center, children: [
        Positioned.fill(top: 5, bottom: 5, child: CustomPaint(painter: const _RibbonPainter())),
        Positioned.fill(left: 18, right: 18, child: Container(
            decoration: BoxDecoration(color: const Color(0xFF123451),
                border: Border.all(color: const Color(0xFFD9B76A), width: 1.5),
                borderRadius: BorderRadius.circular(2)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: FittedBox(fit: BoxFit.scaleDown, child: Text('MINI AUCTION LITE', style: GoogleFonts.orbitron(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.borderGold)))),
              Text('$room ROOM', style: GoogleFonts.barlowCondensed(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 2, color: Colors.white)),
            ]))),
      ]));
}
class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(1, 1)..lineTo(w-1, 1)..lineTo(w-14, h/2)
      ..lineTo(w-1, h-1)..lineTo(1, h-1)..lineTo(14, h/2)..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF9A702D));
    canvas.drawPath(path, Paint()..color = const Color(0xFFE8C879)
      ..style = PaintingStyle.stroke..strokeWidth = 1);
  }
  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) => false;
}

class _AngularPainter extends CustomPainter {
  final Color fill, edge;
  const _AngularPainter(this.fill, this.edge);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(12, 1)..lineTo(w-12, 1)..lineTo(w-1, 12)
      ..lineTo(w-1, h-12)..lineTo(w-12, h-1)..lineTo(12, h-1)
      ..lineTo(1, h-12)..lineTo(1, 12)..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, Paint()..color = edge..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }
  @override
  bool shouldRepaint(covariant _AngularPainter oldDelegate) => oldDelegate.fill != fill || oldDelegate.edge != edge;
}

class _RoomTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  const _RoomTile({required this.label, required this.icon, required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(button: true, child: GestureDetector(
      behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: 222, height: 158,
      child: CustomPaint(painter: _AngularPainter(const Color(0xFF123451), accent), child: Column(
          mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 86, height: 86, decoration: BoxDecoration(shape: BoxShape.circle,
            color: const Color(0xFF07182D), border: Border.all(color: accent, width: 1.3)),
            child: Icon(icon, size: 48, color: accent)),
        const SizedBox(height: 12), Text(label, style: GoogleFonts.barlowCondensed(fontSize: 20,
            fontWeight: FontWeight.bold, color: accent)),
      ])))));
}
