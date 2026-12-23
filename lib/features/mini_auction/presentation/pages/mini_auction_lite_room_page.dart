import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../game/presentation/pages/game_screen.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import 'mini_auction_screen_lite.dart';

/// MS2: shared visual layout only. Each arena has its own route and page.
class MiniAuctionLiteRoomPage extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const MiniAuctionLiteRoomPage({super.key, required this.mode});

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeBloc, HomeState>(
    builder: (context, state) {
      if (state is HomeError) return const MiniAuctionLiteDataError();
      if (state is! HomeLoaded) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return AdaptiveStatusBar(
        color: Theme.of(context).colorScheme.surface,
        child: MiniAuctionLiteRoomBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  MiniAuctionLiteHeader(
                    userData: state.userData,
                    // Home icon still goes to Home, whereas system back
                    // now returns to the preceding arena-selection page.
                    onHome: () => context.go('/home'),
                  ),
                  Expanded(child: _ModeSelection(mode: mode)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ModeSelection extends StatelessWidget {
  final MiniAuctionLiteMode mode;

  const _ModeSelection({
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.borderGold;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 620,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RoyalChampionshipBanner(
                  roomName: mode.miniAuctionItem.name.toUpperCase(),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('ENTRY FEE', style: GoogleFonts.robotoCondensed(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(width: 10),
                    SizedBox(width: 20, height: 20, child: CustomPaint(painter: MiniAuctionLiteCoinPainter())),
                    const SizedBox(width: 6),
                    Text('${mode.miniAuctionItem.fee} COINS', style: GoogleFonts.orbitron(fontSize: 15, fontWeight: FontWeight.w600, color: gold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _PremiumPlayTile(
                      title: 'PLAY ONLINE',
                      description: 'Compete with online players',
                      action: 'PLAY MATCH',
                      icon: Icons.language,
                      colors: const [Color(0xff174D6B), Color(0xff092638)],
                      actionColor: const Color(0xff205B77),
                      onTap: () {
                        playCommonButtonFeedback(CommonButtonFeedback.confirmation);
                        context.go('/game', extra: {
                          'mode': mode,
                          'matchType': MatchTypeEnum.normalMatch,
                          'id': mode.miniAuctionItem.id,
                        });
                      },
                    )),
                    const SizedBox(width: 16),
                    Expanded(child: _PremiumPlayTile(
                      title: 'PLAY WITH FRIENDS',
                      description: 'Enjoy a private auction',
                      action: 'PRIVATE ROOM',
                      icon: Icons.groups_rounded,
                      colors: const [Color(0xff23534A), Color(0xff102D28)],
                      actionColor: const Color(0xff306455),
                      onTap: () {
                        playCommonButtonFeedback(CommonButtonFeedback.confirmation);
                        context.push('/playWithFriends', extra: mode);
                      },
                    )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoyalChampionshipBanner extends StatelessWidget {
  final String roomName;
  const _RoyalChampionshipBanner({required this.roomName});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 480,
      height: 58,
      child: CustomPaint(
        painter: MiniAuctionLiteChampionshipPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('MINI AUCTION LITE', style: GoogleFonts.cinzel(
                  fontSize: 20, fontWeight: FontWeight.w800,
                  color: const Color(0xffF3D58F), letterSpacing: 1,
                )),
                Text('$roomName ROOM', style: GoogleFonts.cinzel(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: Colors.white, letterSpacing: 2.5,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumPlayTile extends StatelessWidget {
  final String title, description, action;
  final IconData icon;
  final List<Color> colors;
  final Color actionColor;
  final VoidCallback onTap;

  const _PremiumPlayTile({required this.title, required this.description,
    required this.action, required this.icon, required this.colors,
    required this.actionColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.borderGold;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 166,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: gold, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(child: IgnorePointer(child: _HammerWatermark())),
              Column(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: colors.first, border: Border.all(color: gold.withValues(alpha: 0.5))),
                    child: Icon(icon, color: gold, size: 32),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: GoogleFonts.orbitron(fontSize: 18, fontWeight: FontWeight.w700, color: gold))),
                  const SizedBox(height: 4),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(description, style: GoogleFonts.montserrat(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white70))),
                  const Spacer(),
                  Container(
                    width: double.infinity, height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: actionColor, borderRadius: BorderRadius.circular(4)),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(action, style: GoogleFonts.oxanium(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle staggered hammer pattern, independent of tile content.
class _HammerWatermark extends StatelessWidget {
  const _HammerWatermark();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const pitchX = 80.0;
          const pitchY = 72.0;
          final columns = (constraints.maxWidth / pitchX).ceil() + 1;
          final rows = (constraints.maxHeight / pitchY).ceil() + 1;
          return Stack(
            children: [
              for (int row = 0; row < rows; row++)
                for (int col = -1; col < columns; col++)
                  Positioned(
                    left: col * pitchX + (row.isOdd ? pitchX / 2 : 0),
                    top: row * pitchY,
                    child: Icon(
                      Icons.gavel_rounded,
                      size: 35,
                      color: AppTheme.borderGold.withValues(alpha: 0.08),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

