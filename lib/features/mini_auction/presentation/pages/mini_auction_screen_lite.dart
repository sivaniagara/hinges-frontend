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
          color: const Color(0xFF071427),
          child: MiniAuctionLiteRoomBackground(
            useModeTheme: true,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final metrics = _MalArenaMetrics.fromHome(
                      context, constraints, userData, items.length,
                    );
                    return Column(
                      children: [
                        MiniAuctionLiteHeader(
                          userData: userData,
                          coinIconKey: coinIconKey,
                          height: metrics.headerHeight,
                          showRuleBook: true,
                        ),

                        /// MAIN CONTENT
                        Expanded(
                          child: _ArenaSelection(
                            items: items,
                            metrics: metrics,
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
                    );
                  },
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
  final VoidCallback? onHome;
  final GlobalKey? coinIconKey;
  final double height;
  final bool showRuleBook;

  const MiniAuctionLiteHeader({
    super.key,
    required this.userData,
    this.onHome,
    this.coinIconKey,
    this.height = 60,
    this.showRuleBook = false,
  });

  // RB3 and O1: only the 50x50 icon button is interactive.
  Widget _circleButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox.square(
      dimension: 50,
      child: IconButton(
        tooltip: label,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: SizedBox.square(
          dimension: 42,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.borderGold, width: 1.2),
            ),
            child: Center(
              child: Icon(icon, color: AppTheme.borderGold, size: 32),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userBar = Align(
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
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRuleBook) ...[
          _circleButton(
            icon: HomeFunctionalIcons.ruleBook,
            label: 'Rule Book',
            onPressed: () {
              playCommonButtonFeedback(CommonButtonFeedback.navigation);
              context.push('/ruleBook/miniAuctionLiteRuleBook');
            },
          ),
          const SizedBox(width: 8),
        ],
        _circleButton(
          icon: Icons.home_outlined,
          label: 'Home',
          onPressed: () {
            playCommonButtonFeedback(CommonButtonFeedback.navigation);
            if (onHome != null) {
              onHome!();
            } else {
              context.pop();
            }
          },
        ),
      ],
    );

    // Home's approved zero extra top gap, with the safe area still applied.
    // Very narrow windows reserve a second bar row, not overlapping controls.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (showRuleBook && constraints.maxWidth < 380) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 50, child: userBar),
                const SizedBox(height: 4),
                SizedBox(
                  height: 50,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(fit: BoxFit.scaleDown, child: actions),
                  ),
                ),
              ],
            );
          }
          return SizedBox(
            height: height,
            child: Row(
              children: [
                Expanded(child: userBar),
                const SizedBox(width: 8),
                actions,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// ================= ARENA SELECTION =================

/// MS4 / HS7: mirror the finalized Home sizing calculation, including the
/// five-column 10% width reduction, then the approved 14% MAL increase (5% narrower than RS7).
/// Preserve the earlier wider gap and exact Home-derived height.
class _MalArenaMetrics {
  final double tileWidth;
  final double tileHeight;
  final double gap;
  final double side;
  final double headerHeight;
  final int columns;
  final bool compact;

  const _MalArenaMetrics({
    required this.tileWidth,
    required this.tileHeight,
    required this.gap,
    required this.side,
    required this.headerHeight,
    required this.columns,
    required this.compact,
  });

  static double _measure(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static _MalArenaMetrics fromHome(
      BuildContext context,
      BoxConstraints constraints,
      UserDataEntity userData,
      int count,
      ) {
    final narrow = constraints.maxWidth < 680;
    final twoRows = constraints.maxWidth < 400 ||
        constraints.maxHeight > constraints.maxWidth;
    final compact = constraints.maxHeight < 360 || narrow;
    final side = compact ? 10.0 : 12.0;
    final width = math.max(1.0, constraints.maxWidth - 2 * side);
    final contentWidth = math.max(0.0, constraints.maxWidth - 20);
    final homeColumns = twoRows ? 3 : 5;
    final baseGap = (width * .014)
        .clamp(8.0, 12.0)
        .clamp(0.0, width / (2 * homeColumns)).toDouble();
    final homeTileWidth =
        ((width - baseGap * (homeColumns - 1)) / homeColumns) * .90;
    final homeGap = (baseGap + 6.0)
        .clamp(0.0, (width - homeTileWidth * homeColumns) / (homeColumns - 1))
        .toDouble();

    // Match Home's header/footer reservations, including its compact fallback.
    // This reads the account name for measurement only; it never changes it.
    final displayName = LengthLimitingTextInputFormatter(
      15, maxLengthEnforcement: MaxLengthEnforcement.enforced,
    ).formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: userData.userName.toUpperCase()),
    ).text;
    final nameWidth = _measure(
      context, displayName,
      GoogleFonts.oxanium(
        fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: .5,
      ),
    ).clamp(0.0, 132.0).toDouble();
    final coinWidth = _measure(
      context, userData.coinWon.toString(),
      GoogleFonts.robotoCondensed(
        fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: .3,
      ),
    );
    final actionsWidth = (contentWidth * (narrow ? .43 : .36))
        .clamp(180.0, 240.0).toDouble();
    final splitTop = contentWidth < 460 ||
        contentWidth - actionsWidth - 12 <
            (163 + nameWidth + coinWidth) * .82;
    final footerIconSize = compact ? 44.0 : 50.0;
    final footerStyle = GoogleFonts.oxanium(
      fontSize: 13, fontWeight: FontWeight.bold,
    );
    final footerSideWidth = footerIconSize + 5 + math.max(
      _measure(context, 'RULE BOOK', footerStyle),
      _measure(context, 'EXIT', footerStyle),
    );
    final splitFooter =
        contentWidth - 2 * footerSideWidth - 16 < 120;
    final homeTop = (compact ? 44.0 : 52.0) + (splitTop ? 56.0 : 0.0);
    final homeFooter = footerIconSize + (compact ? 6.0 : 14.0) +
        (splitFooter ? footerIconSize + 4.0 : 0.0);
    final homeArenaFixed = 47.0 + (compact ? 11.0 : 14.0) +
        (compact ? 4.0 : 7.0);
    final homeMinimum = homeTop + homeFooter + homeArenaFixed +
        (twoRows ? 302.0 : 145.0) + 2.0;
    final homeHeight = math.max(constraints.maxHeight, homeMinimum);
    final homeTileArea = homeHeight - homeTop - homeFooter -
        homeArenaFixed - 2.0;
    final tileHeight = twoRows
        ? (homeTileArea - homeGap) / 2
        : homeTileArea;

    // RS7: retain the exact RS4 gap, derived from the original Home
    // width, not the enlarged width. Cap the new width by remaining space.
    final columns = math.max(1, math.min(count, twoRows ? 2 : 4));
    final maxGap = columns == 1 ? 0.0 :
    math.max(0.0, (width - homeTileWidth * columns) / (columns - 1));
    final gap = math.min(homeGap * 2, maxGap);
    final maxTileWidth = math.max(
      0.0, (width - gap * (columns - 1)) / columns,
    );
    // Reduce the final RS7 width by exactly 5%, including its fit cap.
    final tileWidth = math.min(homeTileWidth * 1.20, maxTileWidth) * .95;
    return _MalArenaMetrics(
      tileWidth: tileWidth,
      tileHeight: tileHeight,
      gap: gap,
      side: side,
      headerHeight: constraints.maxWidth < 400 ? 104.0 : (compact ? 50.0 : 52.0),
      compact: compact,
      columns: columns,
    );
  }
}

class _ArenaSelection extends StatelessWidget {
  final List<MiniAuctionItem> items;
  final Function(MiniAuctionItem) onSelect;
  final _MalArenaMetrics metrics;

  const _ArenaSelection({
    required this.items,
    required this.onSelect,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (items.length / metrics.columns).ceil();
        // MS6: Home's banner position and footer reservation. Keep the
        // increased horizontal spacing and original height, with the finalized 5% reduction from RS7.
        final top = metrics.compact ? 0.0 : 3.0;
        final bannerGap = metrics.compact ? 11.0 : 18.0;
        final footerHeight = metrics.compact ? 48.0 : 64.0;
        final neededHeight = top + 47 + bannerGap +
            rows * metrics.tileHeight + (rows - 1) * metrics.gap +
            footerHeight + 2;
        final contentHeight = math.max(neededHeight, constraints.maxHeight);
        final content = SizedBox(
          height: contentHeight,
          width: constraints.maxWidth,
          child: Padding(
            padding: EdgeInsets.fromLTRB(metrics.side, top, metrics.side, 2),
            child: Column(
              children: [
                const _EsportsRoomBanner(),
                SizedBox(height: bannerGap),
                for (var row = 0; row < rows; row++) ...[
                  if (row > 0) SizedBox(height: metrics.gap),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = row * metrics.columns;
                      i < math.min(items.length, (row + 1) * metrics.columns);
                      i++) ...[
                        if (i > row * metrics.columns)
                          SizedBox(width: metrics.gap),
                        SizedBox(
                          key: ValueKey(items[i].id),
                          width: metrics.tileWidth,
                          height: metrics.tileHeight,
                          child: MiniAuctionLiteCard(
                            image: items[i].image,
                            fee: items[i].fee.toString(),
                            isLocked: items[i].locked,
                            shakeTravel: (metrics.gap / 2 - 1)
                                .clamp(0.0, 12.0).toDouble(),
                            onTap: () {
                              playCommonButtonFeedback(CommonButtonFeedback.selection);
                              onSelect(items[i]);
                            },
                            miniAuctionItem: items[i],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const Spacer(),
                SizedBox(
                  height: footerHeight,
                  child: const _MalModeFooter(),
                ),
              ],
            ),
          ),
        );
        // Same fallback principle as HS7: never cut off information or
        // reduce the tiles unpredictably in an unusually short viewport.
        return neededHeight > constraints.maxHeight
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
    // Same 340x47 Home banner and reserved 26x17 crown region.
    return SizedBox(
      width: 340,
      height: 47,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 17,
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              painter: const _MalHomeBannerPainter(),
              child: FractionallySizedBox(
                widthFactor: .72,
                heightFactor: .70,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'CHOOSE YOUR AUCTION ROOM',
                      maxLines: 1,
                      style: GoogleFonts.orbitron(
                        color: AppTheme.borderGold,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            child: IgnorePointer(
              child: SizedBox(
                width: 26,
                height: 17,
                child: CustomPaint(painter: _MalHomeCrownPainter()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// K: the shared Home container uses its original navy/gold palette.
// L exemption: the surrounding page uses Home navy; MAL red identity is on the tiles.
class _MalHomeBannerPainter extends CustomPainter {
  const _MalHomeBannerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    // Preserve the existing 340 × 30 reference proportions.
    canvas.scale(size.width / 340, size.height / 30);
    const gold = Color(0xFFD9B76A);
    const brightGold = Color(0xFFF4D58B);

    final plate = Path()
      ..moveTo(22, 1)
      ..lineTo(332, 1)
      ..lineTo(318, 29)
      ..lineTo(8, 29)
      ..close();

    canvas.drawPath(
      plate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF19466B), Color(0xFF061C38)],
        ).createShader(const Rect.fromLTWH(8, 1, 324, 28)),
    );
    canvas.drawPath(
      plate,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.bevel,
    );

    // Slim, inset angular rails, not wide decorative wings.
    final rails = Paint()
      ..color = gold.withValues(alpha: 0.55)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(50, 5)
        ..lineTo(26, 5)
        ..lineTo(16, 25)
        ..lineTo(43, 25),
      rails,
    );
    canvas.drawPath(
      Path()
        ..moveTo(297, 5)
        ..lineTo(324, 5)
        ..lineTo(314, 25)
        ..lineTo(290, 25),
      rails,
    );

    // Two equal diagonal sports marks on either end.
    final slashPaint = Paint()..color = brightGold;
    for (final x in [29.0, 37.0, 300.0, 308.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x + 5, 9)
          ..lineTo(x + 8, 9)
          ..lineTo(x + 2, 21)
          ..lineTo(x - 1, 21)
          ..close(),
        slashPaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MalHomeBannerPainter oldDelegate) => false;
}

/// CR1: compact metallic-red crown above the AS1 banner.
class _MalHomeCrownPainter extends CustomPainter {
  const _MalHomeCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / 20, size.height / 14);

    final crown = Path()
      ..moveTo(1.2, 3.2)
      ..lineTo(5.5, 6.2)
      ..lineTo(10, 1)
      ..lineTo(14.5, 6.2)
      ..lineTo(18.8, 3.2)
      ..lineTo(16.2, 11.2)
      ..lineTo(3.8, 11.2)
      ..close();

    canvas.drawPath(
      crown,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFF9AA0),
            Color(0xFFE75865),
            Color(0xFF9F2036),
          ],
        ).createShader(const Rect.fromLTWH(0, 0, 20, 14)),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..color = const Color(0xFFF07878)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    );

    final highlight = Paint()..color = const Color(0xFFFF9AA0);
    canvas.drawCircle(const Offset(10, 1), 0.9, highlight);
    canvas.drawCircle(const Offset(1.3, 3.2), 0.65, highlight);
    canvas.drawCircle(const Offset(18.7, 3.2), 0.65, highlight);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3.8, 12, 12.4, 2),
        const Radius.circular(0.5),
      ),
      Paint()..color = const Color(0xFFF07878),
    );
    // A miniature, contrasting auction gavel on the red face.
    canvas.save();
    canvas.translate(10, 8.0);
    canvas.rotate(-0.60);
    final gavelInk = Paint()..shader = _Rd5Palette.silverBevel.createShader(
      const Rect.fromLTWH(-2.6, -1.9, 5.2, 5.0),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2.6, -1.9, 5.2, 1.8),
        const Radius.circular(0.35),
      ),
      gavelInk,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-0.55, -0.2, 1.1, 3.3),
        const Radius.circular(0.35),
      ),
      gavelInk,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MalHomeCrownPainter oldDelegate) => false;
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

/// MF2 + CS1: Home branding structure, with no enclosing container.
/// Future modes can use their own approved caption and mode accent.
class _MalModeFooter extends StatelessWidget {
  const _MalModeFooter();

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF4D58B);
    final accent = AuctionModePalette.of(AuctionModeEnum.miniAuctionLite).accent;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 266),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'MINI AUCTION '),
                        TextSpan(text: 'LITE', style: TextStyle(color: accent)),
                      ],
                    ),
                    maxLines: 1,
                    style: GoogleFonts.russoOne(
                      color: gold,
                      fontSize: 16,
                      letterSpacing: .25,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                const SizedBox(
                  width: 180,
                  height: 7,
                  child: CustomPaint(painter: _MalBrandDividerPainter()),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Rd5Metallic(
                    gradient: _Rd5Palette.silverTextGradient,
                    child: Text(
                      'QUICK BIDS, SMART CHOICES',
                      maxLines: 1,
                      style: GoogleFonts.cinzel(
                        color: _Rd5Palette.silverText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .8,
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

// DL1 — exactly the Home footer's original line geometry.
class _MalBrandDividerPainter extends CustomPainter {
  const _MalBrandDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final y = size.height / 2;
    final line = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00D9B76A), Color(0xFFF4D58B),
          Color(0xFFF4D58B), Color(0x00D9B76A)],
        stops: [0, .40, .60, 1],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, y), Offset(w / 2 - 15, y), line);
    canvas.drawLine(Offset(w / 2 + 15, y), Offset(w, y), line);
    final gold = Paint()..color = const Color(0xFFF4D58B);
    for (final offset in [-10.0, 0.0, 10.0]) {
      final x = w / 2 + offset;
      final r = offset == 0 ? 3.2 : 2.0;
      canvas.drawPath(Path()
        ..moveTo(x, y-r)
        ..lineTo(x+r, y)
        ..lineTo(x, y+r)
        ..lineTo(x-r, y)
        ..close(), gold);
    }
  }

  @override
  bool shouldRepaint(covariant _MalBrandDividerPainter oldDelegate) => false;
}

/// ================= CARD =================

class MiniAuctionLiteCard extends StatefulWidget {
  final String image;
  final VoidCallback onTap;
  final String fee;
  final bool isLocked;
  final MiniAuctionItem miniAuctionItem;
  final double shakeTravel;

  const MiniAuctionLiteCard({
    super.key,
    required this.image,
    required this.onTap,
    required this.fee,
    required this.isLocked,
    required this.miniAuctionItem,
    this.shakeTravel = 12,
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
    final tier = widget.miniAuctionItem.miniAuctionLiteModeEnum;
    const silver = _Rd5Palette.silverText;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            _shakeAnimation.value *
                widget.shakeTravel.clamp(0.0, 12.0).toDouble() / 12,
            0,
          ),
          child: child,
        ),
        child: CustomPaint(
          painter: _ChampionshipTilePainter(tier),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
            child: Column(
              children: [
                // RD6: gold lock at the Home-style upper-right corner.
                // 8px from top, 10px from right (6 outer + 4 inner).
                // Keep the previous 35px combined top/row reservation so
                // that the body, fee, and info button do not move down.
                SizedBox(
                  height: 27,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final available = math.max(0.0, constraints.maxWidth - 8);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: math.max(66.0, available),
                            height: 27,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Center(
                                      child: _Rd5PrestigeInsignia(tier: tier),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: widget.isLocked
                                      ? const Icon(
                                    HomeFunctionalIcons.lock,
                                    color: AppTheme.borderGold,
                                    size: 20,
                                  )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 120,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 104,
                                height: 42,
                                child: CustomPaint(
                                  painter: const _Rd5MedallionPainter(),
                                  child: const Center(
                                    child: _Rd5Metallic(
                                      gradient: _Rd5Palette.silverTextGradient,
                                      child: Icon(
                                        Icons.gavel_rounded,
                                        size: 27,
                                        color: _Rd5Palette.silverText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              SizedBox(
                                width: 120,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: _Rd5Metallic(
                                    gradient: _Rd5Palette.silverTextGradient,
                                    child: Text(
                                      widget.miniAuctionItem.name.toUpperCase(),
                                      maxLines: 1,
                                      style: GoogleFonts.russoOne(
                                        color: silver,
                                        fontSize: 21,
                                        letterSpacing: .5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 104,
                                height: 5,
                                child: CustomPaint(
                                  painter: const _Rd5DividerPainter(),
                                ),
                              ),
                              const _Rd5MetallicLabel(),
                              const SizedBox(height: 3),
                              SizedBox(
                                width: 120,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CustomPaint(
                                          painter: MiniAuctionLiteCoinPainter(),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      _Rd5Metallic(
                                        gradient: _Rd5Palette.goldTextGradient,
                                        child: Text(
                                          '${widget.fee} COINS',
                                          style: GoogleFonts.montserrat(
                                            color: AppTheme.borderGold,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Same Home info icon; keep its separate 48x44 hit region.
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
                    icon: const _Rd5Metallic(
                      gradient: _Rd5Palette.silverTextGradient,
                      child: Icon(
                        HomeFunctionalIcons.info,
                        color: _Rd5Palette.silverText,
                        size: 24,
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

/// RS7: plain Home Screen navy colour tone for the Mini Auction Lite page.
/// Legacy callers can still
/// use the original IBL pattern without an unapproved UI change.
class MiniAuctionLiteRoomBackground extends StatelessWidget {
  final Widget child;
  final bool useModeTheme;
  const MiniAuctionLiteRoomBackground({
    super.key,
    required this.child,
    this.useModeTheme = false,
  });

  @override
  Widget build(BuildContext context) {
    if (useModeTheme) {
      // Approved L exemption: Home's colour tone, without its stadium
      // graphics or a repeated logo pattern. The tiles carry MAL red.
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF071427),
              Color(0xFF153550),
              Color(0xFF07182D),
            ],
            stops: [0, .5, 1],
          ),
        ),
        child: child,
      );
    }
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

/// RD7 + FF16: shared metallic finishes and premium-red tile identity.
class _Rd5Palette {
  static const silverText = Color(0xFFDCE1E9);

  static const silverTextGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF8FAFF), Color(0xFFB0BAC7),
      Color(0xFFEEF2F7), Color(0xFFAAB5C3),
    ],
    stops: [0, .40, .70, 1],
  );

  static const goldTextGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFF0C4), Color(0xFFD6A64C),
      Color(0xFFFFE09A), Color(0xFFB98C3A),
    ],
    stops: [0, .48, .75, 1],
  );

  static const silverBevel = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF9FCFF), Color(0xFFA1ABB8),
      Color(0xFFEEF2F7), Color(0xFF8997A8),
    ],
    stops: [0, .36, .62, 1],
  );
}

/// The mask changes colour only, not the label's size or hit target.
class _Rd5Metallic extends StatelessWidget {
  final Gradient gradient;
  final Widget child;

  const _Rd5Metallic({required this.gradient, required this.child});

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: gradient.createShader,
    blendMode: BlendMode.srcIn,
    child: child,
  );
}

class _Rd5MetallicLabel extends StatelessWidget {
  const _Rd5MetallicLabel();

  @override
  Widget build(BuildContext context) => _Rd5Metallic(
    gradient: _Rd5Palette.goldTextGradient,
    child: Text(
      'ENTRY FEE',
      style: GoogleFonts.cinzel(
        color: AppTheme.borderGold,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// RD6: the original Home angular outline, with progressive accents.
/// RD7: distinct, static red tile textures beneath the contents.
class _ChampionshipTilePainter extends CustomPainter {
  final MiniAuctionLiteModeEnum tier;
  const _ChampionshipTilePainter(this.tier);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 2 || h < 2) return;
    final bounds = Offset.zero & size;
    final palette = AuctionModePalette.of(AuctionModeEnum.miniAuctionLite);
    final c = (size.shortestSide * .25).clamp(1.0, 10.0).toDouble();
    final outer = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)
      ..lineTo(1, h-c)..lineTo(1, c)..close();

    final topRed = switch (tier) {
      MiniAuctionLiteModeEnum.classic => const Color(0xFF612334),
      MiniAuctionLiteModeEnum.premium => const Color(0xFF76273A),
      MiniAuctionLiteModeEnum.elite => const Color(0xFF8A3044),
      MiniAuctionLiteModeEnum.royal => const Color(0xFF9D354B),
    };
    canvas.drawPath(outer, Paint()..shader = RadialGradient(
      center: const Alignment(0, -.66),
      radius: .90,
      colors: [topRed, palette.base, palette.dark],
      stops: const [0, .65, 1],
    ).createShader(bounds));
    // Patterns are intentionally behind the existing content, clipped to
    // the tile, with no added widgets, animation, or hit region.
    if (size.shortestSide >= 34) {
      canvas.save();
      canvas.clipPath(outer, doAntiAlias: true);
      _paintRd7Pattern(canvas, size);
      canvas.restore();
    }

    // Corrected RS8: identical metallic-silver exterior for every tier.
    // The original red fill and the four RD7 patterns remain unchanged.
    final border = Paint()
      ..shader = _Rd5Palette.silverBevel.createShader(bounds)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(outer, border);
    if (size.shortestSide < 34) return;

    // One red angular accent at each original Home-style diagonal corner.
    // No additional inner lines or Royal rails; the prestige insignias and
    // RD7 textures distinguish the tiers without moving any content.
    final accent = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF49BA2), Color(0xFFD34C61), Color(0xFFF07878)],
        stops: [0, .55, 1],
      ).createShader(bounds)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final corners = Path()
      ..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)
      ..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, accent);
  }

  void _paintRd7Pattern(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final scale = math.min(1.0, size.shortestSide / 120);
    switch (tier) {
      case MiniAuctionLiteModeEnum.classic:
      // Fine brushed metal. A single low-opacity diagonal direction.
        final pitch = math.max(2.5, 4.2 * scale);
        final ink = Paint()
          ..color = const Color(0xFFD5C4CC).withValues(alpha: .095)
          ..strokeWidth = .55 * scale;
        for (double x = -h; x <= w + h; x += pitch) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), ink);
        }
        break;
      case MiniAuctionLiteModeEnum.premium:
      // Staggered honeycomb, with a single stroked Path to avoid seams.
        final radius = 11.0 * scale;
        final dx = 1.5 * radius;
        final dy = math.sqrt(3) * radius;
        final grid = Path();
        final cols = (w / dx).ceil() + 2;
        final rows = (h / dy).ceil() + 2;
        for (var col = -1; col < cols; col++) {
          for (var row = -1; row < rows; row++) {
            final cx = col * dx;
            final cy = (row + (col.isOdd ? .5 : 0)) * dy;
            for (var k = 0; k < 6; k++) {
              final theta = math.pi * k / 3;
              final x = cx + radius * math.cos(theta);
              final y = cy + radius * math.sin(theta);
              if (k == 0) {
                grid.moveTo(x, y);
              } else {
                grid.lineTo(x, y);
              }
            }
            grid.close();
          }
        }
        canvas.drawPath(grid, Paint()
          ..color = const Color(0xFFCCD4DF).withValues(alpha: .16)
          ..strokeWidth = .6 * scale
          ..style = PaintingStyle.stroke);
        break;
      case MiniAuctionLiteModeEnum.elite:
      // RD7: spaced, diagonal metallic bands with a softer centre,
      // distinct from both Classic's fine brushing and Royal's circuitry.
      // The outer tile clip is already active; no layout or hit areas change.
        final bounds = Offset.zero & size;
        Paint stripe(Color color, double width) => Paint()
          ..shader = LinearGradient(
            colors: [
              color.withValues(alpha: .48),
              color.withValues(alpha: .24),
              color.withValues(alpha: .06),
              color.withValues(alpha: .06),
              color.withValues(alpha: .24),
              color.withValues(alpha: .48),
            ],
            stops: const [0, .17, .36, .64, .83, 1],
          ).createShader(bounds)
          ..strokeWidth = width * scale;
        final edge = stripe(const Color(0xFF7B8799), 3.4);
        final band = stripe(const Color(0xFFBCC8D8), 2.2);
        final sheen = stripe(const Color(0xFFE0E7F0), .7);
        final fine = stripe(const Color(0xFFD9E3EF), .75);
        final stripePitch = 50.4 * scale * math.sqrt(2);
        void diagonal(double x, Paint ink) {
          canvas.drawLine(Offset(x, 0), Offset(x - h, h), ink);
        }
        for (double x = 0; x <= w + h + stripePitch; x += stripePitch) {
          diagonal(x, edge);
          diagonal(x, band);
          diagonal(x - 1.15 * scale, sheen);
          diagonal(x + 8.25 * scale * math.sqrt(2), fine);
        }
        break;
      case MiniAuctionLiteModeEnum.royal:
      // RD7: reserve interconnected circuit paths and terminal nodes
      // exclusively for Royal; increase their contrast without animation.
        const traceCount = 3;
        const opacity = .49;
        final traceInk = Paint()
          ..color = const Color(0xFFDBE4F1).withValues(alpha: opacity)
          ..strokeWidth = 1.05 * scale
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.miter;
        final terminalInk = Paint()
          ..color = const Color(0xFFDBE4F1).withValues(alpha: opacity)
          ..strokeWidth = .95 * scale
          ..style = PaintingStyle.stroke;
        final terminalFill = Paint()
          ..color = const Color(0xFF661E31);
        // Coordinates are local to the tile and mirror at its centre.
        for (final mirror in [false, true]) {
          Offset point(double x, double y) =>
              Offset(mirror ? w - x * scale : x * scale, y);
          void trace(List<Offset> vertices) {
            final p = Path()..moveTo(vertices.first.dx, vertices.first.dy);
            for (final v in vertices.skip(1)) {
              p.lineTo(v.dx, v.dy);
            }
            canvas.drawPath(p, traceInk);
          }
          void terminal(Offset p) {
            canvas.drawCircle(p, 2.25 * scale, terminalFill);
            canvas.drawCircle(p, 2.25 * scale, terminalInk);
          }
          for (var i = 0; i < traceCount; i++) {
            final x = 8.0 + i * 4;
            final vertices = [
              point(x, h * (.15 + i * .035)),
              point(x, h * (.28 + i * .025)),
              point(x + 5, h * (.31 + i * .025)),
              point(x + 5, h * (.61 + i * .025)),
              point(x, h * (.64 + i * .025)),
              point(x, h * (.85 - i * .035)),
            ];
            trace(vertices);
            terminal(vertices.first);
            terminal(vertices.last);
          }
          for (final y in [h * .12, h * .88]) {
            final points = [
              point(25, y),
              point(40, y),
              point(46, y + (y < h / 2 ? 4 : -4) * scale),
            ];
            trace(points);
            terminal(points.last);
          }
          for (final y in [h * .45, h * .70]) {
            final points = [point(8, y), point(4, y - 4 * scale)];
            trace(points);
            terminal(points.last);
          }
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ChampionshipTilePainter oldDelegate) =>
      oldDelegate.tier != tier;
}

/// Diamond, star, shield and crown share the reserved prestige row.
class _Rd5PrestigeInsignia extends StatelessWidget {
  final MiniAuctionLiteModeEnum tier;
  const _Rd5PrestigeInsignia({required this.tier});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 20,
      child: CustomPaint(painter: _Rd5InsigniaPainter(tier)),
    );
  }
}

class _Rd5InsigniaPainter extends CustomPainter {
  final MiniAuctionLiteModeEnum tier;
  const _Rd5InsigniaPainter(this.tier);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / 26, size.height / 20);
    final silver = Paint()..shader = _Rd5Palette.silverBevel.createShader(
      const Rect.fromLTWH(0, 0, 26, 20),
    );
    final path = Path();
    switch (tier) {
      case MiniAuctionLiteModeEnum.classic:
        path..moveTo(13, 2)..lineTo(21, 10)..lineTo(13, 18)
          ..lineTo(5, 10)..close();
        canvas.drawPath(path, silver);
        break;
      case MiniAuctionLiteModeEnum.premium:
        for (var i = 0; i < 10; i++) {
          final angle = -math.pi / 2 + i * math.pi / 5;
          final radius = i.isEven ? 9.0 : 4.0;
          final x = 13 + math.cos(angle) * radius;
          final y = 10 + math.sin(angle) * radius;
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        canvas.drawPath(path..close(), silver);
        break;
      case MiniAuctionLiteModeEnum.elite:
        path..moveTo(13, 1)..quadraticBezierTo(17, 5, 22, 5)
          ..lineTo(22, 10)..quadraticBezierTo(21, 15, 13, 19)
          ..quadraticBezierTo(5, 15, 4, 10)..lineTo(4, 5)
          ..quadraticBezierTo(9, 5, 13, 1)..close();
        canvas.drawPath(path, silver);
        canvas.drawPath(
          Path()..moveTo(13, 5)..lineTo(17, 10)..lineTo(13, 15)
            ..lineTo(9, 10)..close(),
          Paint()..color = const Color(0xFF586779),
        );
        break;
      case MiniAuctionLiteModeEnum.royal:
        path..moveTo(1, 4)..lineTo(7, 9)..lineTo(13, 1)
          ..lineTo(19, 9)..lineTo(25, 4)..lineTo(22, 15)
          ..lineTo(4, 15)..close();
        canvas.drawPath(path, silver);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(4, 17, 22, 19),
            const Radius.circular(1),
          ), silver,
        );
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Rd5InsigniaPainter oldDelegate) =>
      oldDelegate.tier != tier;
}

/// All four retain the simple circular medallion with a silver gavel.
class _Rd5MedallionPainter extends CustomPainter {
  const _Rd5MedallionPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 1.5;
    if (radius <= 3) return;
    final circle = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(center, radius, Paint()..shader = const RadialGradient(
      center: Alignment(-.3, -.4),
      colors: [Color(0xFF692A35), Color(0xFF39141E)],
    ).createShader(circle));
    canvas.drawCircle(center, radius, Paint()
      ..shader = _Rd5Palette.silverBevel.createShader(circle)
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(covariant _Rd5MedallionPainter oldDelegate) => false;
}

class _Rd5DividerPainter extends CustomPainter {
  const _Rd5DividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 6 || size.height <= 0) return;
    final y = size.height / 2;
    final line = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00B4BAC4), Color(0xFFB4BAC4), Color(0x00B4BAC4)],
      ).createShader(Offset.zero & size)
      ..strokeWidth = .75;
    canvas.drawLine(Offset(3, y), Offset(size.width - 3, y), line);
  }

  @override
  bool shouldRepaint(covariant _Rd5DividerPainter oldDelegate) => false;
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
      useModeTheme: true,
      child: GameErrorOverlay(
        message: 'Please reload to try again',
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
                        : 'Please try again later',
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
