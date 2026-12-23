import 'dart:math' as math;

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
import '../../../ads/bloc/ad_bloc.dart';
import '../../../game/presentation/pages/game_screen.dart';
import '../../../ads/bloc/ad_event.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../../home/domain/entities/auction_category_item_entity.dart';
import '../../../home/domain/entities/user_data_entity.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../../../home/presentation/widgets/currency_burst_overlay.dart';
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

// Separate top-level push routes keep the original arena-selection page in
// the back stack. Existing /miniAuctionLite, /game and private routes stay unchanged.
String miniAuctionLiteRoomPath(MiniAuctionLiteModeEnum mode) => switch (mode) {
  MiniAuctionLiteModeEnum.classic => '/miniAuctionLiteClassicRoom',
  MiniAuctionLiteModeEnum.premium => '/miniAuctionLitePremiumRoom',
  MiniAuctionLiteModeEnum.elite => '/miniAuctionLiteEliteRoom',
  MiniAuctionLiteModeEnum.royal => '/miniAuctionLiteRoyalRoom',
};

/// Reuse the authoritative arena data and the existing unlock requirements.
List<MiniAuctionItem> miniAuctionLiteItemsForUser(UserDataEntity userData) {
  return userData.categoryAndItsItem.miniAuctionLiteCategoryId.map((miniAuctionLiteItem) {
    AuctionCategoryItemEntity auctionCategoryItemEntity =
    userData.auctionCategoryItem.firstWhere((e) => e.categoryItemId == miniAuctionLiteItem.id);
    final imageAndMode = {
      AppIds.miniAuctionLiteClassicId: (AppImages.miniAuctionLiteClassic, MiniAuctionLiteModeEnum.classic, false),
      AppIds.miniAuctionLitePremiumId: (AppImages.miniAuctionLitePremium, MiniAuctionLiteModeEnum.premium, !(userData.miniAuctionLiteClassicPlayed >= 50)),
      AppIds.miniAuctionLiteEliteId: (AppImages.miniAuctionLiteElite, MiniAuctionLiteModeEnum.elite, !(userData.miniAuctionLitePremiumPlayed >= 50)),
      AppIds.miniAuctionLiteRoyalId: (AppImages.miniAuctionLiteRoyal, MiniAuctionLiteModeEnum.royal, !(userData.miniAuctionLiteElitePlayed >= 50)),
    };
    final id = auctionCategoryItemEntity.id;
    final details = imageAndMode[id];
    if (details == null) throw StateError('Unknown arena ID');
    return MiniAuctionItem(
        id: id,
        image: details.$1,
        fee: auctionCategoryItemEntity.coinsGameFees,
        firstPrize: auctionCategoryItemEntity.coinsFirstPrize,
        secondPrize: auctionCategoryItemEntity.coinsSecondPrize,
        thirdPrize: auctionCategoryItemEntity.coinsThirdPrize,
        name: miniAuctionLiteItem.categoryItemName,
        locked: details.$3,
        miniAuctionLiteModeEnum: details.$2
    );
  }).toList();
}

/// ================= SCREEN =================

class MiniAuctionScreen extends StatefulWidget {
  final AuctionItem auctionItem;
  const   MiniAuctionScreen({super.key, required this.auctionItem});

  @override
  State<MiniAuctionScreen> createState() => _MiniAuctionScreenState();
}

mixin MiniAuctionFundsFeedback<T extends StatefulWidget> on State<T> {
  bool _insufficientFlowActive = false;
  bool _rewardFlowActive = false;

  // CS3: destination is the actual small IBL coin glyph, not the bar.
  final GlobalKey coinIconKey = GlobalKey(debugLabel: 'MAL balance coin');
  bool _coinFlightActive = false;
  int _rewardSession = 0;

  // Q: The popup returns a single action. Only the caller opens routes.
  Future<void> showInsufficientCoins(
      UserDataEntity userData,
      MiniAuctionItem item,
      ) async {
    if (!mounted ||
        _insufficientFlowActive ||
        _rewardFlowActive ||
        _coinFlightActive) {
      return;
    }
    _insufficientFlowActive = true;
    Offset? watchAdOrigin;
    try {
      final action = await showDialog<InsufficientCoinsAction>(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: .70),
        builder: (_) => InsufficientCoinsDialog(
          availableCoins: userData.coinWon,
          entryFee: item.fee,
          onWatchAdOrigin: (origin) => watchAdOrigin = origin,
        ),
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      if (action == InsufficientCoinsAction.buyCoins) {
        await context.push('/shop');
      } else if (action == InsufficientCoinsAction.watchAd) {
        await _watchInsufficientCoinsAd(
          userData.userId,
          watchAdOrigin: watchAdOrigin,
        );
      }
    } catch (error) {
      debugPrint('Insufficient coins action failed: $error');
      _showRewardError();
    } finally {
      _insufficientFlowActive = false;
    }
  }

  // N: EP1-style ordinary error popup with safe recovery copy.
  void _showRewardError() {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .70),
      builder: (_) => const _InsufficientAdStatus(loading: false),
    );
  }

  // H/Q: same AdBloc commands and existing IncreaseUserCoins event as Home.
  // Never award coins for simply tapping Watch Ad or closing an ad.
  Future<void> _watchInsufficientCoinsAd(
      String expectedUserId, {
        required Offset? watchAdOrigin,
      }) async {
    if (!mounted || _rewardFlowActive || _coinFlightActive) return;
    _rewardFlowActive = true;
    final session = ++_rewardSession;
    var dispatched = false;
    try {
      final adBloc = context.read<AdBloc>();
      final homeBloc = context.read<HomeBloc>();
      bool isSameUser() {
        if (homeBloc.isClosed) return false;
        final state = homeBloc.state;
        return state is HomeLoaded &&
            state.userData.userId == expectedUserId;
      }

      if (!isSameUser() || adBloc.isClosed) {
        _showRewardError();
        return;
      }

      if (!adBloc.adService.isRewardedReady) {
        final navigator = Navigator.of(context, rootNavigator: true);
        final route = DialogRoute<void>(
          context: context,
          barrierDismissible: false, // I: mandatory processing exemption.
          barrierColor: Colors.black.withValues(alpha: .70),
          builder: (_) => const PopScope(
            canPop: false,
            child: _InsufficientAdStatus(loading: true),
          ),
        );
        bool loaded = false;
        try {
          navigator.push(route);
          // Same pending-load pattern as the existing Home rewarded-ad flow.
          final load = adBloc.adService.loadRewarded();
          adBloc.add(LoadRewardedAd());
          loaded = await load;
        } finally {
          if (navigator.mounted && route.isActive) {
            navigator.removeRoute(route);
          }
        }
        if (!mounted) return;
        if (!loaded || !adBloc.adService.isRewardedReady) {
          _showRewardError();
          return;
        }
      }

      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      if (!isSameUser() || adBloc.isClosed) {
        _showRewardError();
        return;
      }

      bool earned = false;
      bool closed = false;
      bool feedbackStarted = false;

      void rewardFeedback() {
        // Both callback orders are supported: earned then closed, or closed
        // then earned. No animation/sound for an unearned or skipped ad.
        if (!earned || !closed || feedbackStarted) return;
        feedbackStarted = true;
        if (!mounted ||
            session != _rewardSession ||
            ModalRoute.of(context)?.isCurrent == false) {
          return;
        }
        _animateInsufficientReward(
          origin: watchAdOrigin,
          session: session,
          homeBloc: homeBloc,
          expectedUserId: expectedUserId,
        );
      }

      adBloc.add(
        ShowRewardedAd(
          onRewardEarned: () {
            if (earned || homeBloc.isClosed) return;
            final current = homeBloc.state;
            if (current is HomeLoaded &&
                current.userData.userId != expectedUserId) {
              return;
            }
            earned = true;
            // Existing reward value and backend event; no local coin mutation.
            homeBloc.add(IncreaseUserCoins(
              userId: expectedUserId,
              coins: 200,
            ));
            rewardFeedback();
          },
          onAdClosed: () {
            if (closed) return;
            closed = true;
            _rewardFlowActive = false;
            rewardFeedback();
          },
        ),
      );
      dispatched = true;
    } catch (error) {
      debugPrint('Reward advertisement failed: $error');
      _showRewardError();
    } finally {
      // Once the SDK show event is dispatched, its close callback owns the
      // guard. This prevents opening a second action while the ad is active.
      if (!dispatched) _rewardFlowActive = false;
    }
  }

  /// CS3 / S4: reuse Home's existing overlay and timing. Wallet credit stays
  /// exclusively in the earned callback above; animation is presentation only.
  Future<void> _animateInsufficientReward({
    required Offset? origin,
    required int session,
    required HomeBloc homeBloc,
    required String expectedUserId,
  }) async {
    if (!mounted || _coinFlightActive || session != _rewardSession) return;
    _coinFlightActive = true;
    bool overlayStarted = false;
    bool soundPlayed = false;

    bool canPresent() {
      if (!mounted ||
          homeBloc.isClosed ||
          session != _rewardSession ||
          ModalRoute.of(context)?.isCurrent == false) {
        return false;
      }
      final current = homeBloc.state;
      return current is! HomeLoaded ||
          current.userData.userId == expectedUserId;
    }

    void playSoundOnce() {
      if (soundPlayed || !canPresent()) return;
      soundPlayed = true;
      playRewardCollectionAudio();
    }

    try {
      if (origin == null) {
        // Do not invent a start position if the source is unavailable.
        playSoundOnce();
        return;
      }

      // A coin-credit event can temporarily rebuild the balance UI.
      // Wait for the actual target to become available, with a bounded retry.
      for (var attempt = 0; attempt < 24; attempt++) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !canPresent()) return;
        final targetBox = coinIconKey.currentContext?.findRenderObject();
        final overlayBox = Overlay.maybeOf(context, rootOverlay: true)
            ?.context.findRenderObject();

        if (targetBox is RenderBox && targetBox.attached &&
            targetBox.hasSize && overlayBox is RenderBox &&
            overlayBox.attached && overlayBox.hasSize) {
          overlayStarted = true;
          CoinBurstOverlay.show(
            context,
            targetKey: coinIconKey,
            startPosition: origin,
            coinAsset: AppImages.coinMenuIcon,
            coinCount: 12,
            coinSize: (overlayBox.size.shortestSide * .085)
                .clamp(18.0, 36.0).toDouble(),
            stackFirst: true,
            stackDuration: const Duration(milliseconds: 500),
            baseDuration: const Duration(milliseconds: 550),
            staggerDelay: const Duration(milliseconds: 14),
            onFlightStarted: playSoundOnce,
            onComplete: () {
              _coinFlightActive = false;
              // Preserve sound feedback if the overlay could not render.
              playSoundOnce();
            },
          );
          return;
        }
        // A small delay also avoids spinning while the app is between frames.
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }

      // Reward has already been earned. Missing render anchors must not
      // prevent crediting the wallet or leave the controls blocked.
      playSoundOnce();
    } catch (error) {
      overlayStarted = false;
      debugPrint('Insufficient coins reward animation failed: $error');
      playSoundOnce();
    } finally {
      if (!overlayStarted) _coinFlightActive = false;
    }
  }

  bool get entryFeedbackBusy =>
      _insufficientFlowActive || _rewardFlowActive || _coinFlightActive;

  /// A failed check never enters the game or mutates the wallet.
  Future<bool> ensureRoomFunds(MiniAuctionItem item) async {
    if (!mounted || entryFeedbackBusy) return false;
    final current = context.read<HomeBloc>().state;
    if (current is! HomeLoaded) {
      _showRewardError();
      return false;
    }
    if (current.userData.coinWon < item.fee) {
      await showInsufficientCoins(current.userData, item);
      return false;
    }
    return true;
  }
}

class PrivateRoomBalance extends StatelessWidget {
  final GlobalKey coinIconKey;
  final int fee;
  const PrivateRoomBalance({super.key, required this.coinIconKey, required this.fee});

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeBloc, HomeState>(
    builder: (context, state) => Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Image.asset(AppImages.coinMenuIcon, key: coinIconKey, width: 23, height: 23),
          const SizedBox(width: 5),
          Text('Balance: ${state is HomeLoaded ? state.userData.coinWon : "—"}',
            style: GoogleFonts.robotoCondensed(
              color: AppTheme.borderGold, fontWeight: FontWeight.w700, fontSize: 14)),
        ]),
        Text('Entry fee: $fee coins', style: GoogleFonts.robotoCondensed(
          color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
      ],
    ),
  );
}

class _MiniAuctionScreenState extends State<MiniAuctionScreen>
    with MiniAuctionFundsFeedback<MiniAuctionScreen> {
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
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeError) return const MiniAuctionLiteDataError();
        if (state is! HomeLoaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final userData = state.userData;
        List<MiniAuctionItem> items = [];

        try {
          if (widget.auctionItem.auctionModeEnum == AuctionModeEnum.miniAuctionLite) {
            items = miniAuctionLiteItemsForUser(userData);
          }
        } on StateError {
          return const MiniAuctionLiteDataError();
        } on TypeError {
          return const MiniAuctionLiteDataError();
        }
        if (items.isEmpty) return const MiniAuctionLiteDataError();

        return AdaptiveStatusBar(
          color: Theme.of(context).colorScheme.surface,
          child: MiniAuctionLiteRoomBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Column(
                  children: [
                    MiniAuctionLiteHeader(
                      userData: userData,
                      coinIconKey: coinIconKey,
                    ),

                    /// MAIN CONTENT
                    Expanded(
                      child: _ArenaSelection(
                        items: items,
                        onSelect: (item) {
                          if (entryFeedbackBusy || item.locked) return;
                          if (userData.coinWon < item.fee) {
                            showInsufficientCoins(userData, item);
                          } else {
                            // Public arena: go directly to the existing allocation flow.
                            context.go('/game', extra: {
                              'mode': MiniAuctionLiteMode(item),
                              'matchType': MatchTypeEnum.normalMatch,
                              'id': item.id,
                            });
                          }
                        },
                      ),
                    ),

                  ],
                ),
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

class MiniAuctionLiteHeader extends StatelessWidget {
  final UserDataEntity userData;

  const MiniAuctionLiteHeader({
    super.key,
    required this.userData,
    this.onHome,
    this.coinIconKey,
  });

  final VoidCallback? onHome;
  final GlobalKey? coinIconKey;

  @override
  Widget build(BuildContext context) {
    // I: approved 0px extra top spacing. SafeArea remains on the screen.
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: TopUserBar(
                    loading: false,
                    userData: userData,
                    coinIconKey: coinIconKey,
                    onAddTap: () {
                      playCommonButtonFeedback(CommonButtonFeedback.navigation);
                      context.push('/shop');
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox.square(
              dimension: 50,
              child: IconButton(
                tooltip: 'Home',
                padding: EdgeInsets.zero,
                onPressed: () {
                  playCommonButtonFeedback(CommonButtonFeedback.navigation);
                  if (onHome != null) {
                    onHome!();
                  } else {
                    context.pop();
                  }
                },
                icon: SizedBox.square(
                  dimension: 42,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.borderGold, width: 1.2),
                    ),
                    child: const Center(
                      child: Icon(Icons.home_outlined,
                          color: AppTheme.borderGold, size: 32),
                    ),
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
    // MS3: the original championship title is now above the arena banner.
    // Layout reserves all gaps; no translated tiles or shared painted pixels.
    return LayoutBuilder(
      builder: (context, constraints) {
        const side = 20.0;
        const gap = 16.0;
        final width = math.max(0.0, constraints.maxWidth - side * 2);
        final columns = math.min(items.length, width < 420 ? 2 : 4);
        final rows = (items.length / columns).ceil();
        final tileWidth = math.max(1.0, (width - gap * (columns - 1)) / columns);
        const fixedHeight = 40.0 + 8 + 30 + 14 + 8 + 12;
        final available = constraints.maxHeight - fixedHeight - (rows - 1) * gap;
        final tileHeight = (available / rows).clamp(150.0, 225.0).toDouble();
        final content = Padding(
          padding: const EdgeInsets.fromLTRB(side, 8, side, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _ArenaModeTitle(),
              const SizedBox(height: 8),
              const _EsportsRoomBanner(),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in items)
                    SizedBox(
                      key: ValueKey(item.id),
                      width: tileWidth,
                      height: tileHeight,
                      child: MiniAuctionLiteCard(
                        image: item.image,
                        fee: item.fee.toString(),
                        isLocked: item.locked,
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.selection);
                          onSelect(item);
                        },
                        miniAuctionItem: item,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        // The usual landscape layout fits without scrolling. Keep controls
        // accessible in unusually short windows or narrow multi-row layouts.
        return fixedHeight + rows * tileHeight + (rows - 1) * gap >
            constraints.maxHeight
            ? SingleChildScrollView(child: content)
            : Align(alignment: Alignment.topCenter, child: content);
      },
    );
  }
}

/// ================= MODE SELECTION =================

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
    canvas.drawPath(outline, Paint()..shader = LinearGradient(
      colors: [
        const Color(0xff103D60),
        AuctionModePalette.of(AuctionModeEnum.miniAuctionLite).base,
      ],
    ).createShader(Offset.zero & size));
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

class MiniAuctionLiteChampionshipPainter extends CustomPainter {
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
  bool shouldRepaint(covariant MiniAuctionLiteChampionshipPainter oldDelegate) => false;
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
          style: GoogleFonts.cinzel(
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

class _ArenaModeTitle extends StatelessWidget {
  const _ArenaModeTitle();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: CustomPaint(
          painter: MiniAuctionLiteChampionshipPainter(),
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
      playCommonButtonFeedback(CommonButtonFeedback.unavailable);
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
            child: Column(
              children: [
                // F: the lock has a reserved row so it cannot obscure the title.
                SizedBox(
                  height: 20,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: widget.isLocked
                        ? const Icon(HomeFunctionalIcons.lock,
                        color: AppTheme.borderGold, size: 20)
                        : null,
                  ),
                ),
                Expanded(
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
                            child: Icon(Icons.gavel_rounded, color: accent, size: 25),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(widget.miniAuctionItem.name.toUpperCase(),
                                maxLines: 1,
                                style: GoogleFonts.oxanium(
                                    color: accent, fontSize: 19,
                                    fontWeight: FontWeight.w700, letterSpacing: 1)),
                          ),
                          Divider(color: accent.withValues(alpha: 0.5), height: 5, thickness: 1),
                          Text('ENTRY FEE', style: GoogleFonts.robotoCondensed(
                              color: const Color(0xffD1D9E5), fontSize: 12,
                              fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(width: 18, height: 18,
                                    child: CustomPaint(painter: MiniAuctionLiteCoinPainter())),
                                const SizedBox(width: 5),
                                Text('${widget.fee} COINS', style: GoogleFonts.roboto(
                                    color: Colors.white, fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 48,
                  height: 44,
                  child: IconButton(
                    tooltip: 'Room information',
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      playCommonButtonFeedback(CommonButtonFeedback.standard);
                      showClassicRoomDialog(context, widget.miniAuctionItem);
                    },
                    icon: const Icon(HomeFunctionalIcons.info,
                        color: AppTheme.borderGold, size: 24),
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

/// Existing background: upright staggered IBL logos (unchanged).
class MiniAuctionLiteRoomBackground extends StatelessWidget {
  final Widget child;
  const MiniAuctionLiteRoomBackground({super.key, required this.child});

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


class MiniAuctionLiteCoinPainter extends CustomPainter {
  const MiniAuctionLiteCoinPainter();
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
  bool shouldRepaint(covariant MiniAuctionLiteCoinPainter oldDelegate) => false;
}

// N: reuse the existing Home error panel and recovery event. No new backend API.
class MiniAuctionLiteDataError extends StatelessWidget {
  final bool invalidRoute;
  const MiniAuctionLiteDataError({super.key, this.invalidRoute = false});

  void _reload(BuildContext context) {
    playCommonButtonFeedback(CommonButtonFeedback.standard);
    if (invalidRoute) {
      context.go('/home');
      return;
    }
    final authState = context.read<UserAuthBloc>().state;
    String? uid;
    if (authState is EmailAuthenticated) {
      uid = authState.user.uid;
    } else if (authState is GoogleAuthenticated) {
      uid = authState.user.uid;
    } else if (authState is GuestAuthenticated) {
      uid = authState.user.uid;
    }
    if (uid == null || uid.isEmpty) {
      context.go('/home');
      return;
    }
    context.read<HomeBloc>().add(FetchUserData(uid));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: MiniAuctionLiteRoomBackground(
      child: GameErrorOverlay(
        message: 'Please reload to try again.',
        onRetry: () => _reload(context),
      ),
    ),
  );
}


/// I/N: HN2 status panel. Loading uses the mandatory-processing exemption;
/// the ordinary EP1 error has outside-tap dismissal and a CB1 OK button.
class _InsufficientAdStatus extends StatelessWidget {
  final bool loading;
  const _InsufficientAdStatus({required this.loading});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: CustomPaint(
        painter: const RoomInfoPanelPainter(AppTheme.borderGold),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 260,
                    height: 34,
                    child: CustomPaint(
                      painter: const RoomInfoHeaderPainter(AppTheme.borderGold),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              loading ? 'AD REWARDS' : 'SOMETHING WENT WRONG',
                              style: GoogleFonts.cinzel(
                                color: AppTheme.borderGold,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (loading)
                    const SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(
                        color: AppTheme.borderGold,
                        strokeWidth: 2.5,
                      ),
                    )
                  else
                    const Icon(Icons.error_outline_rounded,
                        color: AppTheme.borderGold, size: 32),
                  const SizedBox(height: 10),
                  Text(
                    loading
                        ? 'Loading advertisement...'
                        : 'Please try again later.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!loading) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (ModalRoute.of(context)?.isCurrent == false) return;
                          playCommonButtonFeedback(CommonButtonFeedback.standard);
                          Navigator.pop(context);
                        },
                        child: SizedBox(
                          width: 120,
                          height: 44,
                          child: Center(
                            child: SizedBox(
                              width: 120,
                              height: 34,
                              child: CustomPaint(
                                painter: const _AdStatusButtonPainter(),
                                child: Center(
                                  child: Text(
                                    'OK',
                                    style: GoogleFonts.oxanium(
                                      color: const Color(0xFF07182D),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdStatusButtonPainter extends CustomPainter {
  const _AdStatusButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const cut = 8.0;
    final path = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF2C7), Color(0xFFD8B45C)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _AdStatusButtonPainter oldDelegate) => false;
}

