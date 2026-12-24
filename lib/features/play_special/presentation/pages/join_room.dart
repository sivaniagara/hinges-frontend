import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette;
import '../../../game/presentation/pages/game_screen.dart';
import '../../../mini_auction/presentation/pages/mini_auction_screen_lite.dart';

class JoinRoom extends StatefulWidget {
  final MiniAuctionLiteMode mode;
  const JoinRoom({super.key, required this.mode});

  @override
  State<JoinRoom> createState() => _JoinRoomState();
}

class _JoinRoomState extends State<JoinRoom>
    with MiniAuctionFundsFeedback<JoinRoom> {
  final TextEditingController roomCodeController = TextEditingController();
  bool _entering = false;
  bool _pasting = false;
  bool _errorOpen = false;
  String? _inputError;

  @override
  void dispose() {
    roomCodeController.dispose();
    super.dispose();
  }

  Future<void> _showError(String message) async {
    if (!mounted || _errorOpen) return;
    _errorOpen = true;
    try {
      await showDialog<void>(
        context: context, barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: .70),
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent, elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: _RoomErrorPanel(message: message, onClose: () {
            playCommonButtonFeedback(CommonButtonFeedback.navigation);
            Navigator.of(dialogContext).pop();
          }),
        ),
      );
    } finally {
      _errorOpen = false;
    }
  }

  // Q8: use the existing OS clipboard, without assuming code length or charset.
  Future<void> _pasteCode() async {
    if (_pasting || _entering) return;
    setState(() => _pasting = true);
    playCommonButtonFeedback(CommonButtonFeedback.standard);
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      final code = data?.text?.trim();
      if (code == null || code.isEmpty) {
        setState(() => _inputError = 'No room code found in the clipboard.');
        return;
      }
      roomCodeController.value = TextEditingValue(
          text: code, selection: TextSelection.collapsed(offset: code.length));
      setState(() => _inputError = null);
    } catch (_) {
      if (mounted) await _showError('Unable to paste the room code. Please try again later.');
    } finally {
      if (mounted) setState(() => _pasting = false);
    }
  }

  // Q7/Q9/Q10/Q11: all submit paths use one guarded method.
  Future<void> _enterRoom() async {
    if (_entering) return;
    final code = roomCodeController.text.trim();
    if (code.isEmpty) {
      setState(() => _inputError = 'Please enter a room code.');
      return;
    }
    setState(() => _entering = true);
    FocusScope.of(context).unfocus();
    final allowed = await ensureRoomFunds(widget.mode.miniAuctionItem);
    if (!mounted) return;
    if (!allowed) {
      setState(() => _entering = false);
      return;
    }
    playCommonButtonFeedback(CommonButtonFeedback.confirmation);
    try {
      context.go('/game', extra: {
        'mode': widget.mode,
        'matchType': MatchTypeEnum.roomMatch,
        'roomCode': code,
        'id': widget.mode.miniAuctionItem.id,
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _entering = false);
      await _showError('Please try again later.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = roomCodeController.text.trim().isNotEmpty && !_entering;
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Scaffold(
        backgroundColor: const Color(0xFF07182D),
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: IgnorePointer(child: _RoomBackground())),
            _RoomLayout(
              title: 'JOIN ROOM',
              room: widget.mode.miniAuctionItem.name.toUpperCase(),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 410),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: _b(const Color(0xFF0B2540)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrivateRoomBalance(coinIconKey: coinIconKey, fee: widget.mode.miniAuctionItem.fee),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 320,
                        child: TextFormField(
                          controller: roomCodeController,
                          textAlign: TextAlign.center,
                          textInputAction: TextInputAction.done,
                          enabled: !_entering,
                          onChanged: (_) => setState(() => _inputError = null),
                          onFieldSubmitted: (_) => _enterRoom(),
                          style: GoogleFonts.robotoMono(
                              fontSize: 25, fontWeight: FontWeight.bold,
                              color: AppTheme.borderGold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF040F20),
                            hintText: 'ENTER ROOM CODE',
                            hintStyle: GoogleFonts.robotoCondensed(
                                fontSize: 16, color: const Color(0xFF9AAEC4),
                                letterSpacing: .6),
                            prefixIcon: const Icon(Icons.keyboard_outlined,
                                color: Color(0xFF9AAEC4)),
                            suffixIcon: IconButton(
                              tooltip: 'Paste room code',
                              onPressed: _pasting || _entering ? null : _pasteCode,
                              icon: const Icon(Icons.content_paste_outlined,
                                  color: AppTheme.borderGold),
                            ),
                            errorText: _inputError,
                            errorMaxLines: 2,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: const BorderSide(color: AppTheme.borderGold)),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: const BorderSide(color: AppTheme.borderGold)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: const BorderSide(color: AppTheme.borderGold, width: 1.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _Action(label: 'ENTER ROOM',
                          icon: Image.asset(AppImages.enterRoomIcon, width: 26),
                          onTap: ready ? _enterRoom : null,
                          height: 46, fill: const Color(0xFFC7A252),
                          edge: const Color(0xFFF4D58B), ink: const Color(0xFF07182D)),
                    ],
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


// CR3 / JR3: size headers and action plates to their contents; preserve their
// existing painters and reserve independent space for the Return control.
class _RoomLayout extends StatelessWidget {
  final String title, room;
  final Widget content;
  const _RoomLayout({required this.title, required this.room, required this.content});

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
                      child: _ModeRibbon(room: room),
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
                const SizedBox(height: 8),
                _RoomTitle(title),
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

class _Action extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;
  final double height;
  final Color fill, edge, ink;

  const _Action({required this.label, required this.icon, required this.onTap,
    required this.height, required this.fill, required this.edge, required this.ink});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        // At least 44px touch height without increasing the visible plate.
        padding: EdgeInsets.symmetric(vertical: math.max(0.0, (44 - height) / 2)),
        child: Opacity(
          opacity: onTap == null ? .50 : 1,
          child: CustomPaint(
            painter: _AngularPainter(fill, edge),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height, minWidth: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 10),
                    Flexible(child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label, style: GoogleFonts.oxanium(
                          fontSize: 18, fontWeight: FontWeight.w700, color: ink)),
                    )),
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

BoxDecoration _b(Color color) => BoxDecoration(
  color: color,
  border: Border.all(color: AppTheme.borderGold, width: 1.5),
  borderRadius: BorderRadius.circular(6),
);

// N / EP1: standard user-facing error panel. No backend diagnostic text.
class _RoomErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback onClose;
  const _RoomErrorPanel({
    required this.message,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ChampionshipInfoPainter(AppTheme.borderGold),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 298,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 270,
                height: 34,
                child: CustomPaint(
                  painter: _InfoTitlePainter(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Center(child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Something Went Wrong', style: GoogleFonts.cinzel(
                          color: AppTheme.borderGold, fontSize: 17,
                          fontWeight: FontWeight.w800)),
                    )),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.borderGold, size: 30),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                      color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [
                  _ErrorButton(label: 'OK', onTap: onClose),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ErrorButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _ErrorButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 120, height: 44,
        child: Center(child: SizedBox(
          width: 120, height: 34,
          child: CustomPaint(
            painter: _RewardButtonPainter(),
            child: Center(child: Text(label, style: GoogleFonts.oxanium(
                fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF07182D)))),
          ),
        )),
      ),
    ),
  );
}

class _RoomBackground extends StatelessWidget {
  const _RoomBackground();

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

class _AngularPainter extends CustomPainter {
  final Color fill, edge;

  const _AngularPainter(this.fill, this.edge);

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
  bool shouldRepaint(covariant _AngularPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.edge != edge;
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
  Color get accent => AppTheme.borderGold;
  static const base = Color(0xFF19466B);
  static const dark = Color(0xFF061C38);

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

    // I: slim upper and lower inset rails.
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
      ..color = const Color(0xFFF4D58B)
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
  bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) => false;
}

class _RewardButtonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(8, 1)..lineTo(w-8, 1)
      ..lineTo(w-1, 8)..lineTo(w-1, h-8)..lineTo(w-8, h-1)
      ..lineTo(8, h-1)..lineTo(1, h-8)..lineTo(1, 8)..close();
    canvas.drawPath(path, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFFFFE7A3), Color(0xFFD6A63F), Color(0xFFB58A34)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFE7A3)
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }
  @override
  bool shouldRepaint(covariant _RewardButtonPainter oldDelegate) => false;
}

