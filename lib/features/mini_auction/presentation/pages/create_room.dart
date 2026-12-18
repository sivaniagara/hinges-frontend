import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';

import '../../../../core/utils/dialog_box_and_bottom_sheet_utils.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../game/presentation/bloc/game_bloc.dart';
import '../../../game/presentation/pages/game_screen.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import 'mini_auction_screen.dart';

class CreateRoom extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const CreateRoom({super.key, required this.mode});

  /// 📋 COPY FUNCTION
  void copyRoomCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));

    final overlay = Overlay.of(context);

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _SimpleCopyToast(
        onClose: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
  }
  /// 📲 WHATSAPP SHARE
  Future<void> shareViaWhatsApp(String code) async {
    final message = Uri.encodeComponent(
      "🎮 Join my room!\nRoom Code: $code",
    );

    final url = Uri.parse("https://wa.me/?text=$message");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {

    return BlocListener<GameBloc, GameState>(
      listener: (context, state) {

        /// 🔄 LOADING
        if (state is RoomCodeLoading) {
          showLoadingDialog(context, message: "Generating Room Code...");
        }

        /// ✅ SUCCESS
        else if (state is RoomCodeLoaded) {
          Navigator.pop(context);
        }

        /// ❌ ERROR
        else if (state is RoomCodeError) {
          Navigator.pop(context);

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) {
              return Dialog(
                backgroundColor: const Color(0xFF082F5D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: Colors.amber),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      const Icon(Icons.error_outline, color: Colors.red, size: 40),
                      const SizedBox(height: 15),

                      Text(
                        "FAILED TO GENERATE CODE",
                        style: GoogleFonts.barlowCondensed(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [

                          /// 🔁 RETRY
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              context.read<GameBloc>().add(GetRoomCode());
                            },
                            child: const Text("RETRY"),
                          ),

                          /// ❌ CANCEL
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("CANCEL"),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        }
      },

      child: AdaptiveStatusBar(
        color: Theme.of(context).colorScheme.surface,
        child: Scaffold(
          backgroundColor: const Color(0xFF07182D),
          body: Stack(
            children: [
              const Positioned.fill(child: _RoomBackground()),
              Positioned.fill(child: Center(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 8),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const _RoomTitle('CREATE ROOM'),
                      _ModeRibbon(room: mode.miniAuctionItem.name.toUpperCase()),
                      BlocBuilder<GameBloc, GameState>(builder: (context, state) {
                        final code = state is RoomCodeLoaded ? state.roomCode : null;
                        return Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: [
                          Container(width: 460, height: 83, padding: const EdgeInsets.all(10),
                              decoration: _b(const Color(0xFF0B2540)), child: Row(children: [
                                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text('YOUR ROOM CODE', style: GoogleFonts.barlowCondensed(color: Colors.white70, fontSize: 13, letterSpacing: 2)),
                                  const SizedBox(height: 4),
                                  Container(height: 40, alignment: Alignment.center, decoration: _b(const Color(0xFF040F20)),
                                    child: state is RoomCodeLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.borderGold))
                                        : state is RoomCodeError ? const Icon(Icons.error, color: Colors.red)
                                        : Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: FittedBox(fit: BoxFit.scaleDown,
                                        child: Text(code ?? '......', style: GoogleFonts.robotoMono(fontSize: 25, fontWeight: FontWeight.bold, color: AppTheme.borderGold, letterSpacing: 3)))),
                                  ),
                                ])),
                                const SizedBox(width: 12),
                                _Action(label: 'COPY CODE', icon: const Icon(Icons.copy, color: AppTheme.borderGold, size: 20),
                                    onTap: code == null ? null : () { playSoundFromList(7); copyRoomCode(context, code); },
                                    width: 176, height: 42, fill: const Color(0xFF183B60), edge: AppTheme.borderGold, ink: AppTheme.borderGold),
                              ])),
                          _Action(label: 'SHARE CODE VIA WHATSAPP', icon: Image.asset(AppImages.whatsapp, width: 30),
                              onTap: code == null ? null : () { playVibrateOnly(); shareViaWhatsApp(code); },
                              width: 460, height: 44, fill: const Color(0xFF123B2B), edge: const Color(0xFF62C9A0), ink: const Color(0xFFC9F6DE)),
                        ]);
                      }),
                      _Action(label: 'ENTER THE ROOM', icon: Image.asset(AppImages.enterRoomIcon, width: 24),
                          onTap: () {
                            try {
                              playVibrateOnly();
                              final homeLoaded = context.read<HomeBloc>().state as HomeLoaded;
                              final state = context.read<GameBloc>().state;
                              if (state is RoomCodeLoaded) {
                                context.go('/game', extra: {'mode': mode, 'matchType': MatchTypeEnum.roomMatch,
                                  'roomCode': state.roomCode, 'hostId': homeLoaded.userData.userId, 'id': mode.miniAuctionItem.id});
                              }
                            } catch (e) { debugPrint(e.toString()); }
                          }, width: 260, height: 36, fill: const Color(0xFFC7A252), edge: const Color(0xFFF4D58B), ink: const Color(0xFF07182D)),
                    ],
                  ))))),

              Positioned(
                top: 0,
                right: 0,
                child: BackIcon(),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _SimpleCopyToast extends StatefulWidget {
  final VoidCallback onClose;

  const _SimpleCopyToast({required this.onClose});

  @override
  State<_SimpleCopyToast> createState() => _SimpleCopyToastState();
}

class _SimpleCopyToastState extends State<_SimpleCopyToast> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 1), () {
      widget.onClose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 80, // 👈 small top popup (you can adjust)
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: _b(const Color(0xFF082F5D)),
            child: Text(
              "CODE COPIED",
              style: GoogleFonts.barlowCondensed(
                color: Colors.amber,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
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
