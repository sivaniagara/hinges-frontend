import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:hinges_frontend/core/utils/app_ids.dart';
import 'package:hinges_frontend/features/home/presentation/bloc/home_bloc.dart';
import 'package:hinges_frontend/features/home/presentation/widgets/top_user_bar.dart';
import 'package:hinges_frontend/core/presentation/widgets/adaptive_status_bar.dart';
import 'package:hinges_frontend/core/theme/app_theme.dart';
import 'package:hinges_frontend/core/utils/app_images.dart';

import '../../../../core/utils/so_loud.dart';
import '../../../game/presentation/pages/game_screen.dart';
import '../../../home/domain/entities/auction_category_item_entity.dart';
import '../../../home/domain/entities/user_data_entity.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../widgets/golden_dialog.dart';
import '../widgets/insufficient_coins_dialog.dart';

/// ================= MODEL =================
enum MiniAuctionLiteModeEnum {classic, premium, elite, royal}
class MiniAuctionItem {
  final String id;
  final String image;
  final int fee;
  final int firstPrize;
  final int secondPrize;
  final int thirdPrize;
  final String name;
  final bool locked;
  final MiniAuctionLiteModeEnum miniAuctionLiteModeEnum;

  const MiniAuctionItem({
    required this.id,
    required this.image,
    required this.fee,
    required this.firstPrize,
    required this.secondPrize,
    required this.thirdPrize,
    required this.name,
    required this.locked,
    required this.miniAuctionLiteModeEnum,
  });
}

class MiniAuctionLiteMode {
  final MiniAuctionItem miniAuctionItem;
  MiniAuctionLiteMode(this.miniAuctionItem);
}

/// ================= SCREEN =================

class MiniAuctionScreen extends StatefulWidget {
  final AuctionItem auctionItem;
  const   MiniAuctionScreen({super.key, required this.auctionItem});

  @override
  State<MiniAuctionScreen> createState() => _MiniAuctionScreenState();
}

class _MiniAuctionScreenState extends State<MiniAuctionScreen> {
  MiniAuctionLiteMode? selectedMode;

  @override
  void initState() {
    super.initState();

    /// Fullscreen landscape
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final userData = state.userData;
        List<MiniAuctionItem> items = [];

        if (widget.auctionItem.auctionModeEnum == AuctionModeEnum.miniAuctionLite) {
          items = userData.categoryAndItsItem.miniAuctionLiteCategoryId.map((miniAuctionLiteItem) {
            AuctionCategoryItemEntity auctionCategoryItemEntity =
            userData.auctionCategoryItem.firstWhere((e) => e.categoryItemId == miniAuctionLiteItem.id);
            final imageAndMode = {
              AppIds.miniAuctionLiteClassicId: (AppImages.miniAuctionLiteClassic, MiniAuctionLiteModeEnum.classic, false),
              AppIds.miniAuctionLitePremiumId: (AppImages.miniAuctionLitePremium, MiniAuctionLiteModeEnum.premium, !(userData.miniAuctionLiteClassicPlayed >= 50)),
              AppIds.miniAuctionLiteEliteId: (AppImages.miniAuctionLiteElite, MiniAuctionLiteModeEnum.elite, !(userData.miniAuctionLitePremiumPlayed >= 50)),
              AppIds.miniAuctionLiteRoyalId: (AppImages.miniAuctionLiteRoyal, MiniAuctionLiteModeEnum.royal, !(userData.miniAuctionLiteElitePlayed >= 50)),
            };
            final id = auctionCategoryItemEntity.id;
            return MiniAuctionItem(
                id: id,
                image: imageAndMode[id]!.$1,
                fee: auctionCategoryItemEntity.coinsGameFees,
                firstPrize: auctionCategoryItemEntity.coinsFirstPrize,
                secondPrize: auctionCategoryItemEntity.coinsSecondPrize,
                thirdPrize: auctionCategoryItemEntity.coinsThirdPrize,
                name: miniAuctionLiteItem.categoryItemName,
                locked: imageAndMode[id]!.$3,
                miniAuctionLiteModeEnum: imageAndMode[id]!.$2
            );
          }).toList();
        }

        return AdaptiveStatusBar(
          color: Theme.of(context).colorScheme.surface,
          child: _RoomPatternBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  _Header(userData: userData),

                  /// MAIN CONTENT
                  Expanded(
                    child: selectedMode == null
                        ? _ArenaSelection(
                      items: items,
                      onSelect: (item) {
                        if (userData.coinWon < item.fee) {
                          showDialog(
                            context: context,
                            builder: (context) => const InsufficientCoinsDialog(),
                          );
                        } else {
                          setState(() {
                            selectedMode = MiniAuctionLiteMode(item);
                          });
                        }
                      },
                    )
                        : _ModeSelection(
                      mode: selectedMode!,
                      size: size,
                    ),
                  ),

                  if (selectedMode == null) const _BottomBar(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void showClassicRoomDialog(BuildContext context,MiniAuctionItem miniAuctionItem) {
  showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.7),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: GoldenDialog(miniAuctionItem: miniAuctionItem),
      );
    },
  );
}

/// ================= HEADER =================

class _Header extends StatelessWidget {
  final UserDataEntity userData;

  const _Header({required this.userData});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            right: 65,
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TopUserBar(
                  loading: false,
                  userData: userData,
                  onAddTap: () {
                    playTap();
                    context.push('/shop');
                  },
                ),
              ),
            ),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: GestureDetector(
              onTap: () {
                playVibrateOnly(duration: 10);
                context.pop();
              },
              child: Image.asset(AppImages.homeMenuIcon, width: 50),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= ARENA SELECTION =================

class _ArenaSelection extends StatelessWidget {
  final List<MiniAuctionItem> items;
  final Function(MiniAuctionItem) onSelect;

  const _ArenaSelection({
    required this.items,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _EsportsRoomBanner(),
          const SizedBox(height: 5),
          Transform.translate(
            offset: const Offset(0, 10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                height: (constraints.maxHeight - 45).clamp(0.0, MediaQuery.sizeOf(context).height * 0.4).toDouble(),
                child: Row(
                  spacing: 16,
                  children: items.map((item) {
                    return Expanded(
                      child: MiniAuctionLiteCard(
                        image: item.image,
                        fee: item.fee.toString(),
                        isLocked: item.locked,
                        onTap: () {
                          playSoundFromList(8);
                          onSelect(item);
                        },
                        miniAuctionItem: item,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= MODE SELECTION =================

class _ModeSelection extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  final Size size;

  const _ModeSelection({
    required this.mode,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final gold = AppTheme.borderGold;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                    Text('ENTRY FEE', style: GoogleFonts.rajdhani(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(width: 10),
                    SizedBox(width: 20, height: 20, child: CustomPaint(painter: _IBLCoinPainter())),
                    const SizedBox(width: 6),
                    Text('${mode.miniAuctionItem.fee} COINS', style: GoogleFonts.orbitron(fontSize: 15, fontWeight: FontWeight.w600, color: gold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _PremiumPlayTile(
                      title: 'PLAY ONLINE',
                      description: 'Compete With Online Players',
                      action: 'PLAY MATCH',
                      icon: Icons.language,
                      colors: const [Color(0xff174D6B), Color(0xff092638)],
                      actionColor: const Color(0xff205B77),
                      onTap: () {
                        playSoundFromList(8);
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
                      description: 'Enjoy A Private Auction',
                      action: 'PRIVATE ROOM',
                      icon: Icons.groups_rounded,
                      colors: const [Color(0xff23534A), Color(0xff102D28)],
                      actionColor: const Color(0xff306455),
                      onTap: () {
                        playSoundFromList(8);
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

class _EsportsRoomBanner extends StatelessWidget {
  const _EsportsRoomBanner();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      height: 30,
      child: CustomPaint(
        painter: _EsportsRoomPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('CHOOSE YOUR AUCTION ROOM', style: GoogleFonts.orbitron(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: const Color(0xffF4D58B), letterSpacing: 1,
            )),
          ),
        ),
      ),
    );
  }
}

class _EsportsRoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const gold = Color(0xffD9B76A);
    final outline = Path()..moveTo(24, 1)..lineTo(w - 9, 1)
      ..lineTo(w - 24, h - 1)..lineTo(9, h - 1)..close();
    canvas.drawPath(outline, Paint()..color = const Color(0xff103D60));
    canvas.drawPath(outline, Paint()..color = gold
      ..style = PaintingStyle.stroke..strokeWidth = 1.5);
    for (final x in [1.0, w - 22]) {
      canvas.drawPath(Path()..moveTo(x + 15, 1)..lineTo(x + 20, 1)
        ..lineTo(x + 5, h - 1)..lineTo(x, h - 1)..close(), Paint()..color = gold);
    }
    final line = Paint()..color = const Color(0x66C9A96B)..strokeWidth = 0.6;
    canvas.drawLine(Offset(32, 4), Offset(w - 30, 4), line);
    canvas.drawLine(Offset(30, h - 4), Offset(w - 32, h - 4), line);
  }
  @override
  bool shouldRepaint(covariant _EsportsRoomPainter oldDelegate) => false;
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
        painter: _RoyalChampionshipPainter(),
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

class _RoyalChampionshipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xffD9B76A);
    final w = size.width;
    final h = size.height;
    Path outline(double inset, double bevel) => Path()
      ..moveTo(inset, h / 2)
      ..lineTo(inset + bevel, inset)
      ..lineTo(w - inset - bevel, inset)
      ..lineTo(w - inset, h / 2)
      ..lineTo(w - inset - bevel, h - inset)
      ..lineTo(inset + bevel, h - inset)
      ..close();
    final outer = outline(1, 22);
    canvas.drawPath(outer, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xff19466B), Color(0xff061C38)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(outer, Paint()..color = gold
      ..style = PaintingStyle.stroke..strokeWidth = 1.7);
    canvas.drawPath(outline(6, 19), Paint()..color = gold
      ..style = PaintingStyle.stroke..strokeWidth = 0.7);
    for (final x in [32.0, w - 32.0]) {
      final y = h / 2;
      canvas.drawPath(Path()..moveTo(x, y - 5)
        ..lineTo(x + 5, y)..lineTo(x, y + 5)
        ..lineTo(x - 5, y)..close(), Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(covariant _RoyalChampionshipPainter oldDelegate) => false;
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
                  FittedBox(fit: BoxFit.scaleDown, child: Text(description, style: GoogleFonts.rajdhani(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white70))),
                  const Spacer(),
                  Container(
                    width: double.infinity, height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: actionColor, borderRadius: BorderRadius.circular(4)),
                    child: Text(action, style: GoogleFonts.rajdhani(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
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
                      Icons.gavel,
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

/// ================= TITLE =================

class CrownTitle extends StatelessWidget {
  final String text;
  final double fontSize;

  const CrownTitle({
    super.key,
    required this.text,
    this.fontSize = 20
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Image.asset(AppImages.headerGoldenCrown, width: 150, height: 20),
        Text(
          text,
          style: GoogleFonts.rajdhani(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: AppTheme.borderGold,
          ),
        ),
        Image.asset(AppImages.goldenCrownLine, width: 200, height: 20),
      ],
    );
  }
}

/// ================= GAME CARD =================

class GameCard extends StatelessWidget {
  final String image;
  final VoidCallback onTap;
  final Size size;

  const GameCard({super.key,
    required this.image,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(
        image,
        width: 250,
      ),
    );
  }
}

/// ================= BOTTOM BAR =================

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // IconWithCircularBorder(
          //   image: AppImages.ruleBookMenuIcon,
          //   settingName: "RULE BOOK",
          // ),
          SizedBox(
            width: size.width * 0.4,
            height: 40,
            child: CustomPaint(
              painter: _RoyalChampionshipPainter(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('MINI AUCTION LITE', style: GoogleFonts.cinzel(
                    fontSize: 18, fontWeight: FontWeight.w800,
                    color: const Color(0xffF3D58F),
                  )),
                ),
              ),
            ),
          ),
          // IconWithCircularBorder(
          //   image: AppImages.settingsMenuIcon,
          //   settingName: "SETTINGS",
          // ),
        ],
      ),
    );
  }
}

/// ================= CARD =================

class MiniAuctionLiteCard extends StatefulWidget {
  final String image;
  final VoidCallback onTap;
  final String fee;
  final bool isLocked;
  final MiniAuctionItem miniAuctionItem;

  const MiniAuctionLiteCard({
    super.key,
    required this.image,
    required this.onTap,
    required this.fee,
    required this.isLocked,
    required this.miniAuctionItem,
  });

  @override
  State<MiniAuctionLiteCard> createState() => _MiniAuctionLiteCardState();
}

class _MiniAuctionLiteCardState extends State<MiniAuctionLiteCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    // Damped oscillation: a few back-and-forth wiggles that settle down.
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isLocked) {
      // Give feedback that this card is locked instead of doing nothing.
      playVibrateOnly(duration: 50);
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap();
  }
  @override
  Widget build(BuildContext context) {
    final accent = switch (widget.miniAuctionItem.miniAuctionLiteModeEnum) {
      MiniAuctionLiteModeEnum.classic => const Color(0xffC99562),
      MiniAuctionLiteModeEnum.premium => const Color(0xffC4CDD8),
      MiniAuctionLiteModeEnum.elite => const Color(0xffE7BB50),
      MiniAuctionLiteModeEnum.royal => const Color(0xffA9D7F2),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: child,
        ),
        child: CustomPaint(
          painter: _ChampionshipTilePainter(accent),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(5),
            child: Stack(
              children: [
                Positioned.fill(
                  top: 4,
                  bottom: 30,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 132,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(alpha: 0.08),
                              border: Border.all(color: accent, width: 1.2),
                            ),
                            child: Icon(Icons.gavel, color: accent, size: 25),
                          ),
                          const SizedBox(height: 3),
                          Text(widget.miniAuctionItem.name.toUpperCase(),
                              maxLines: 1,
                              style: GoogleFonts.rajdhani(color: accent, fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          Divider(color: accent.withValues(alpha: 0.5), height: 5, thickness: 1),
                          Text('ENTRY FEE', style: GoogleFonts.roboto(color: const Color(0xffD1D9E5), fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(width: 18, height: 18, child: CustomPaint(painter: _IBLCoinPainter())),
                              const SizedBox(width: 5),
                              Text('${widget.fee} COINS', style: GoogleFonts.roboto(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (widget.isLocked)
                  Positioned(
                    top: 3,
                    right: 3,
                    child: Icon(Icons.lock, color: accent, size: 24),
                  ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        playSoundFromList(7);
                        showClassicRoomDialog(context, widget.miniAuctionItem);
                      },
                      child: SizedBox(
                        width: 48,
                        height: 30,
                        child: Icon(Icons.info_outline, color: accent, size: 24),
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
}

/// D background: upright staggered IBL logos.
class _RoomPatternBackground extends StatelessWidget {
  final Widget child;
  const _RoomPatternBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff07182D),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double logoSize = 55;
                    const double horizontalGap = 110;
                    const double verticalGap = 90;
                    final columns = (constraints.maxWidth / horizontalGap).ceil() + 1;
                    final rows = (constraints.maxHeight / verticalGap).ceil() + 1;
                    return Opacity(
                      opacity: 0.06,
                      child: Stack(
                        children: [
                          for (int row = 0; row < rows; row++)
                            for (int col = -1; col < columns; col++)
                              Positioned(
                                left: col * horizontalGap + (row.isOdd ? horizontalGap / 2 : 0) + 15,
                                top: row * verticalGap + 10,
                                child: Image.asset(
                                  AppImages.indianBiddingLeague,
                                  width: logoSize,
                                  height: logoSize,
                                  fit: BoxFit.contain,
                                ),
                              ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Solid metallic tile with chamfered corners.
class _ChampionshipTilePainter extends CustomPainter {
  final Color accent;
  const _ChampionshipTilePainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 24 || h < 24) return;
    const c = 10.0;
    const inset = 1.0;
    final outline = Path()
      ..moveTo(c, inset)..lineTo(w-c, inset)
      ..lineTo(w-inset, c)..lineTo(w-inset, h-c)
      ..lineTo(w-c, h-inset)..lineTo(c, h-inset)
      ..lineTo(inset, h-c)..lineTo(inset, c)..close();
    final background = switch (accent.toARGB32()) {
      0xffC99562 => const Color(0xff30251E),
      0xffC4CDD8 => const Color(0xff293746),
      0xffE7BB50 => const Color(0xff3D3015),
      0xffA9D7F2 => const Color(0xff203B55),
      _ => const Color(0xff07182D),
    };
    canvas.drawPath(outline, Paint()..shader = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [background, const Color(0xff08172D)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(outline, Paint()..color = accent
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
    final corners = Path();
    for (final sx in [1.0, -1.0]) {
      for (final sy in [1.0, -1.0]) {
        final x = sx > 0 ? 0.0 : w;
        final y = sy > 0 ? 0.0 : h;
        corners.moveTo(x+sx*5, y+sy*23);
        corners.lineTo(x+sx*5, y+sy*12);
        corners.lineTo(x+sx*12, y+sy*5);
        corners.lineTo(x+sx*23, y+sy*5);
      }
    }
    canvas.drawPath(corners, Paint()..color = accent
      ..style = PaintingStyle.stroke..strokeWidth = 1.8);
  }

  @override
  bool shouldRepaint(covariant _ChampionshipTilePainter oldDelegate) =>
      oldDelegate.accent != accent;
}


class _IBLCoinPainter extends CustomPainter {
  const _IBLCoinPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    canvas.drawCircle(center, r, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE7A3), Color(0xFFD6A63F), Color(0xFF9A6B20)]).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFF8D988)..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawCircle(center, r * .76, Paint()..color = const Color(0xFF936A24)..style = PaintingStyle.stroke..strokeWidth = .8);
    final text = TextPainter(text: TextSpan(text: 'IBL', style: GoogleFonts.robotoCondensed(fontSize: size.width * .31, fontWeight: FontWeight.w900, color: const Color(0xFF72501B))), textDirection: TextDirection.ltr)..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
  @override
  bool shouldRepaint(covariant _IBLCoinPainter oldDelegate) => false;
}
