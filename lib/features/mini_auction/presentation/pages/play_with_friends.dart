import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/back_icon.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette;
import 'mini_auction_screen_lite.dart';

class PlayWithFriends extends StatelessWidget {
  final MiniAuctionLiteMode? mode;

  const PlayWithFriends({super.key, this.mode});

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Scaffold(
        backgroundColor: const Color(0xFF07182D),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: IgnorePointer(child: _RoomBackground()),
            ),
            _RoomLayout(
              title: 'PLAY WITH FRIENDS',
              room: mode?.miniAuctionItem.name.toUpperCase(),
              content: LayoutBuilder(
                builder: (context, constraints) {
                  // F/J: both tiles wrap the larger label and icon, remain
                  // equal in size, and scale down only when space is limited.
                  final textStyle = GoogleFonts.oxanium(
                    fontSize: 20, fontWeight: FontWeight.w700,
                  );
                  final textScaler = MediaQuery.textScalerOf(context);
                  var labelWidth = 0.0;
                  var labelHeight = 0.0;
                  for (final label in ['CREATE ROOM', 'JOIN ROOM']) {
                    final painter = TextPainter(
                      text: TextSpan(text: label, style: textStyle),
                      textDirection: Directionality.of(context),
                      textScaler: textScaler,
                    )..layout();
                    labelWidth = math.max(labelWidth, painter.width);
                    labelHeight = math.max(labelHeight, painter.height);
                    painter.dispose();
                  }
                  final gap = constraints.maxWidth < 480 ? 16.0 : 26.0;
                  final available = math.max(1.0, (constraints.maxWidth - gap) / 2);
                  final tileWidth = math.min(
                    available, math.max(86.0, labelWidth) + 20,
                  );
                  final tileHeight = (86 + 12 + labelHeight + 20)
                      .clamp(128.0, 158.0).toDouble();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoomTile(
                        label: 'CREATE ROOM',
                        icon: Icons.add_circle_outline,
                        accent: const Color(0xFFD9B76A),
                        width: tileWidth,
                        height: tileHeight,
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.selection);
                          context.push(mode == null ? '/privateRoomSetup' : '/createRoom',
                            extra: mode ?? PrivateRoomIntent.create);
                        },
                      ),
                      SizedBox(width: gap),
                      _RoomTile(
                        label: 'JOIN ROOM',
                        icon: Icons.login,
                        accent: const Color(0xFF84BCE9),
                        width: tileWidth,
                        height: tileHeight,
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.selection);
                          context.push(mode == null ? '/privateRoomSetup' : '/joinRoom',
                            extra: mode ?? PrivateRoomIntent.join);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomLayout extends StatelessWidget {
  final String title;
  final String? room;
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

class _RoomTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final double width, height;
  final VoidCallback onTap;

  const _RoomTile({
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
              painter: _AngularPainter(const Color(0xFF123451), accent),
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

/// The Home entry is independent of the public arena pages.
enum PrivateRoomIntent { create, join }

/// Temporary frontend setup. The server still supports its existing arena fee
/// only. Do not pass an arbitrary client-side fee to the game or wallet.
class PrivateRoomSetup extends StatefulWidget {
  final PrivateRoomIntent intent;
  const PrivateRoomSetup({super.key, required this.intent});

  @override
  State<PrivateRoomSetup> createState() => _PrivateRoomSetupState();
}

class _PrivateRoomSetupState extends State<PrivateRoomSetup>
    with MiniAuctionFundsFeedback<PrivateRoomSetup> {
  final _fee = TextEditingController();
  String? _arenaId;
  bool _busy = false;

  bool get _creating => widget.intent == PrivateRoomIntent.create;

  @override
  void dispose() {
    _fee.dispose();
    super.dispose();
  }

  Future<void> _continue(MiniAuctionItem item) async {
    if (_busy || entryFeedbackBusy || item.locked) return;
    final entered = _fee.text.trim();
    // A custom fee is preview-only; do not create or join a live room with it.
    if (_creating && entered.isNotEmpty && int.tryParse(entered) != item.fee) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      // The join screen checks the balance when a room code is submitted.
      if (_creating && !await ensureRoomFunds(item)) return;
      if (!mounted) return;
      playCommonButtonFeedback(CommonButtonFeedback.confirmation);
      await context.push(_creating ? '/createRoom' : '/joinRoom',
          extra: MiniAuctionLiteMode(item));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeBloc, HomeState>(
    builder: (context, state) {
      if (state is HomeError) return const MiniAuctionLiteDataError();
      if (state is! HomeLoaded) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final List<MiniAuctionItem> items;
      try {
        items = miniAuctionLiteItemsForUser(state.userData);
      } on StateError {
        return const MiniAuctionLiteDataError();
      } on TypeError {
        return const MiniAuctionLiteDataError();
      }
      final unlocked = items.where((item) => !item.locked).toList();
      if (unlocked.isEmpty) return const MiniAuctionLiteDataError();
      final item = unlocked.firstWhere(
        (item) => item.id == _arenaId,
        orElse: () => unlocked.first,
      );
      final entered = _fee.text.trim();
      final customPreview = _creating &&
          entered.isNotEmpty && int.tryParse(entered) != item.fee;
      final accent = AuctionModePalette.of(AuctionModeEnum.miniAuctionLite).accent;
      final labelStyle = GoogleFonts.robotoCondensed(
        color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700,
      );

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
                title: _creating ? 'CREATE ROOM' : 'JOIN ROOM',
                room: null,
                content: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: CustomPaint(
                      painter: _AngularPainter(const Color(0xFF123451), accent),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('MINI AUCTION LITE', textAlign: TextAlign.center,
                              style: GoogleFonts.cinzel(color: accent,
                                fontWeight: FontWeight.w800, fontSize: 17)),
                            const SizedBox(height: 10),
                            Text(_creating ? 'Choose your arena' : "Choose the host's arena",
                              style: labelStyle),
                            const SizedBox(height: 5),
                            DropdownButtonFormField<String>(
                              key: ValueKey(item.id),
                              initialValue: item.id,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF102A5C),
                              decoration: const InputDecoration(
                                filled: true, fillColor: Color(0xFF07182D),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              style: labelStyle,
                              items: [
                                for (final arena in items)
                                  DropdownMenuItem(
                                    value: arena.id,
                                    enabled: !arena.locked,
                                    child: Text(
                                      '${arena.name.toUpperCase()}${arena.locked ? " (LOCKED)" : ""}',
                                      style: labelStyle.copyWith(color: arena.locked
                                          ? Colors.white38 : Colors.white),
                                    ),
                                  ),
                              ],
                              onChanged: _busy ? null : (id) {
                                if (id == null) return;
                                playCommonButtonFeedback(CommonButtonFeedback.selection);
                                setState(() {
                                  _arenaId = id;
                                  _fee.clear();
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            if (_creating) ...[
                              Text('Entry fee (coins)', style: labelStyle),
                              const SizedBox(height: 5),
                              TextField(
                                controller: _fee,
                                enabled: !_busy,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(9),
                                ],
                                style: labelStyle,
                                decoration: InputDecoration(
                                  hintText: item.fee.toString(),
                                  hintStyle: labelStyle.copyWith(color: Colors.white70),
                                  filled: true,
                                  fillColor: const Color(0xFF07182D),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                customPreview
                                  ? 'Custom fee preview only. Use the standard fee to create a live room.'
                                  : 'Custom entry fees will be available after server integration.',
                                textAlign: TextAlign.center,
                                style: labelStyle.copyWith(color: Colors.white70, fontSize: 12),
                              ),
                              if (customPreview)
                                TextButton(
                                  onPressed: _busy ? null : () {
                                    playCommonButtonFeedback(CommonButtonFeedback.selection);
                                    setState(() => _fee.clear());
                                  },
                                  child: const Text('USE STANDARD FEE'),
                                ),
                            ] else
                              Text('Room-code lookup is pending. Select the same arena as the host.',
                                textAlign: TextAlign.center,
                                style: labelStyle.copyWith(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 10),
                            PrivateRoomBalance(coinIconKey: coinIconKey, fee: item.fee),
                            const SizedBox(height: 10),
                            Center(
                              child: FilledButton(
                                onPressed: _busy || customPreview ? null : () => _continue(item),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.borderGold,
                                  foregroundColor: const Color(0xFF07182D),
                                  minimumSize: const Size(140, 44),
                                  shape: const BeveledRectangleBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(8)),
                                  ),
                                ),
                                child: Text('CONTINUE', style: GoogleFonts.oxanium(
                                  fontSize: 14, fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
