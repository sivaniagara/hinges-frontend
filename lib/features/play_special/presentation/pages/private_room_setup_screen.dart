import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../mini_auction/presentation/pages/mini_auction_screen_lite.dart';
import '../widgets/play_special_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette;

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
              const Positioned.fill(child: IgnorePointer(child: PlaySpecialBackground())),
              PlaySpecialLayout(
                title: _creating ? 'CREATE ROOM' : 'JOIN ROOM',
                room: null,
                content: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: CustomPaint(
                      painter: PlaySpecialAngularPainter(const Color(0xFF123451), accent),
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
