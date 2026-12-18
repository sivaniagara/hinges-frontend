import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import 'mini_auction_screen.dart';
import '../../../game/presentation/pages/game_screen.dart';

class JoinRoom extends StatefulWidget {
  final MiniAuctionLiteMode mode;
  const JoinRoom({super.key, required this.mode});
  @override
  State<JoinRoom> createState() => _JoinRoomState();
}
class _JoinRoomState extends State<JoinRoom> {
  final TextEditingController roomCodeController = TextEditingController();
  @override
  void dispose() { roomCodeController.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(color: Theme.of(context).colorScheme.surface,
        child: Scaffold(backgroundColor: const Color(0xFF07182D), resizeToAvoidBottomInset: true,
            body: Stack(children: [
              const Positioned.fill(child: _RoomBackground()),
              Positioned.fill(child: LayoutBuilder(builder: (context, constraints) {
                final width = (constraints.maxWidth - 110).clamp(0.0, 460.0).toDouble();
                return SingleChildScrollView(child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12),
                    child: SizedBox(width: width, child: Column(mainAxisSize: MainAxisSize.min,
                      spacing: 12, children: [
                        const _RoomTitle('JOIN ROOM'),
                        _ModeRibbon(room: widget.mode.miniAuctionItem.name.toUpperCase()),
                        Container(width: width, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
                            decoration: _b(const Color(0xFF0B2540)), child: Column(mainAxisSize: MainAxisSize.min, spacing: 16, children: [
                              TextFormField(controller: roomCodeController, textAlign: TextAlign.center,
                                  style: GoogleFonts.robotoMono(fontSize: 25, fontWeight: FontWeight.bold, color: AppTheme.borderGold),
                                  decoration: InputDecoration(filled: true, fillColor: const Color(0xFF040F20),
                                      hintText: 'ENTER ROOM CODE', hintStyle: GoogleFonts.barlowCondensed(fontSize: 18, color: const Color(0xFF9AAEC4), letterSpacing: 2),
                                      prefixIcon: const Icon(Icons.keyboard_outlined, color: Color(0xFF9AAEC4)),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: AppTheme.borderGold)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: AppTheme.borderGold)),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: AppTheme.borderGold, width: 1.5)))),
                              _Action(label: 'ENTER THE ROOM', icon: Image.asset(AppImages.enterRoomIcon, width: 26),
                                  onTap: () { context.go('/game', extra: {'mode': widget.mode, 'matchType': MatchTypeEnum.roomMatch,
                                    'roomCode': roomCodeController.text.trim(), 'id': widget.mode.miniAuctionItem.id}); },
                                  width: (width - 52).clamp(0.0, 408.0).toDouble(), height: 46,
                                  fill: const Color(0xFFC7A252), edge: const Color(0xFFF4D58B), ink: const Color(0xFF07182D)),
                            ])),
                      ],
                    )),
                  )),
                ));
              })),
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
class _Action extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;
  final double width, height;
  final Color fill, edge, ink;
  const _Action({required this.label, required this.icon, required this.onTap,
    required this.width, required this.height, required this.fill, required this.edge, required this.ink});
  @override
  Widget build(BuildContext context) => Semantics(button: true, enabled: onTap != null,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
          child: SizedBox(width: width, height: height, child: CustomPaint(painter: _AngularPainter(fill, edge),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [icon, const SizedBox(width: 10), Flexible(child: FittedBox(fit: BoxFit.scaleDown,
                      child: Text(label, style: GoogleFonts.barlowCondensed(fontSize: 20, fontWeight: FontWeight.bold, color: ink))))]))))));
}

BoxDecoration _b(Color color) => BoxDecoration(color: color, border: Border.all(color: AppTheme.borderGold, width: 1.5), borderRadius: BorderRadius.circular(6));
