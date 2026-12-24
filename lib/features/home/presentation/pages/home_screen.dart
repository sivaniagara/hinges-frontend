import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/features/home/presentation/widgets/top_user_bar.dart';
//import 'package:shared_preferences/shared_preferences.dart';
//import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../ads/bloc/ad_bloc.dart';
import '../../../ads/bloc/ad_event.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';

//import '../../../../core/utils/audio_manager.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../game/presentation/widgets/exit_dialog.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../domain/entities/user_data_entity.dart';
import '../bloc/home_bloc.dart';
//import '../widgets/app_background.dart';
import '../widgets/currency_burst_overlay.dart';
import '../widgets/auction_info_dialog.dart';

enum AuctionModeEnum {
  miniAuctionLite,
  miniAuctionPro,
  megaAuctionLite,
  megaAuctionPro,
}

/// L — each auction mode owns a palette. Reuse this palette in its flow
/// when those screens are updated; shared navigation remains blue/gold.
class AuctionModePalette {
  final Color base;
  final Color accent;
  final Color dark;

  const AuctionModePalette(this.base, this.accent, this.dark);

  static const Map<AuctionModeEnum, AuctionModePalette> palettes = {
    AuctionModeEnum.miniAuctionLite: AuctionModePalette(
      Color(0xFF481923), Color(0xFFF07878), Color(0xFF210D16),
    ),
    AuctionModeEnum.miniAuctionPro: AuctionModePalette(
      Color(0xFF123F38), Color(0xFF64CBB0), Color(0xFF081E1B),
    ),
    AuctionModeEnum.megaAuctionLite: AuctionModePalette(
      Color(0xFF49351B), Color(0xFFE7B95C), Color(0xFF241A0C),
    ),
    AuctionModeEnum.megaAuctionPro: AuctionModePalette(
      Color(0xFF38234F), Color(0xFFC5A0F0), Color(0xFF1A1029),
    ),
  };

  static AuctionModePalette of(AuctionModeEnum mode) => palettes[mode]!;
}

// V: display only. The actual account name is never written or changed.
String _homeDisplayName(String name) =>
    LengthLimitingTextInputFormatter(
      15,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
    ).formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: name.toUpperCase()),
    ).text;

/// K — canonical Home icons. Shared functions use gold, not arena tint.
class HomeFunctionalIcons {
  HomeFunctionalIcons._();

  static const IconData friends = Icons.groups_rounded;
  static const IconData rewards = Icons.ondemand_video_outlined;
  static const IconData shop = Icons.shopping_bag_outlined;
  static const IconData settings = Icons.settings_outlined;
  static const IconData ruleBook = Icons.menu_book_outlined;
  static const IconData exit = Icons.logout;
  static const IconData lock = Icons.lock_outline;
  static const IconData info = Icons.info_outline;
  static Color get color => AppTheme.borderGold;
}

class AuctionItem {
  final String image;
  final String route;
  final bool locked;
  final AuctionModeEnum auctionModeEnum;

  const AuctionItem({
    required this.image,
    required this.route,
    required this.locked,
    required this.auctionModeEnum,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // CS3: anchor the animation to the actual visible icons.
  final GlobalKey _adRewardsIconKey = GlobalKey();
  final GlobalKey _coinIconKey = GlobalKey();
  bool _rewardFlowActive = false;
  bool _rewardDialogOpen = false;

  @override
  void initState() {
    super.initState();
    final authState = context.read<UserAuthBloc>().state;
    String uid = '';
    if (authState is EmailAuthenticated) {
      uid = authState.user.uid;
    } else if (authState is GoogleAuthenticated) {
      uid = authState.user.uid;
    } else if (authState is GuestAuthenticated) {
      uid = authState.user.uid;
    }
    context.read<HomeBloc>().add(FetchUserData(uid));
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
        final isLoading = state is HomeLoading || state is HomeInitial;
        final userData = state is HomeLoaded ? state.userData : null;

        final auctionItems = [
          AuctionItem(
            image: AppImages.miniAuctionLite,
            route: "/miniAuctionLite",
            locked: false,
            auctionModeEnum: AuctionModeEnum.miniAuctionLite,
          ),
          AuctionItem(
            image: AppImages.miniAuctionPro,
            route: "",
            locked: true,
            auctionModeEnum: AuctionModeEnum.miniAuctionPro,
          ),
          AuctionItem(
            image: AppImages.megaAuctionLite,
            route: "",
            locked: true,
            auctionModeEnum: AuctionModeEnum.megaAuctionLite,
          ),
          AuctionItem(
            image: AppImages.megaAuctionPro,
            route: "",
            locked: true,
            auctionModeEnum: AuctionModeEnum.megaAuctionPro,
          ),
        ];

        return AdaptiveStatusBar(
          color: Theme.of(context).colorScheme.surface,
          child: CustomPaint(
            painter: _CricketArenaPainter(),
            child: Stack(
              children: [
                Scaffold(
                  backgroundColor: Colors.transparent,
                  body: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final narrow = constraints.maxWidth < 680;
                        final twoRows = constraints.maxWidth < 400 ||
                            constraints.maxHeight > constraints.maxWidth;
                        final compact = constraints.maxHeight < 360 || narrow;

                        // Preserve the landscape layout on phones. On an
                        // unusually short or narrow window, allow scrolling
                        // instead of clipping the content or hit targets.
                        final contentWidth = (constraints.maxWidth - 20)
                            .clamp(0.0, double.infinity).toDouble();
                        final splitTop = _splitTopBar(
                          context, contentWidth, narrow, isLoading, userData,
                        );
                        final footerIconSize = compact ? 44.0 : 50.0;
                        final splitFooter = contentWidth -
                            2 * _footerSideWidth(context, footerIconSize) - 16 < 120;
                        // HS7: five columns in landscape; only unusually
                        // narrow/portrait windows use the equal-size 3+2 grid.
                        final topHeight = (compact ? 44.0 : 52.0) +
                            (splitTop ? 56.0 : 0.0);
                        final footerHeight = footerIconSize +
                            (compact ? 6.0 : 14.0) +
                            (splitFooter ? footerIconSize + 4.0 : 0.0);
                        final arenaMinimum = 47.0 +
                            (compact ? 11.0 : 14.0) +
                            (compact ? 4.0 : 7.0) +
                            (twoRows ? 302.0 : 145.0);
                        final minimumHeight =
                            topHeight + footerHeight + arenaMinimum + 2.0;
                        final needsScroll =
                            constraints.maxHeight < minimumHeight;
                        final height = needsScroll
                            ? minimumHeight
                            : constraints.maxHeight;

                        final content = SizedBox(
                          height: height,
                          width: constraints.maxWidth,
                          child: Column(
                            children: [
                              _buildTopBar(
                                context: context,
                                loading: isLoading,
                                userData: userData,
                                compact: compact,
                                narrow: narrow,
                              ),
                              Expanded(
                                child: _buildArena(
                                  context, auctionItems,
                                  compact: compact,
                                  twoRows: twoRows,
                                ),
                              ),
                              _buildFooter(context, compact: compact),
                              const SizedBox(height: 2),
                              //const SizedBox(height: 6),
                            ],
                          ),
                        );

                        return needsScroll
                            ? SingleChildScrollView(child: content)
                            : content;
                      },
                    ),
                  ),
                ),

                /// ✅ LOADING OVERLAY
                if (state is HomeLoading || state is HomeInitial)
                  const Positioned.fill(child: GameLoadingOverlay()),

                /// ❌ ERROR OVERLAY
                if (state is HomeError)
                  Positioned.fill(
                    child: GameErrorOverlay(
                      key: ValueKey(state),
                      message: state.message,
                      onRetry: () {
                        playCommonButtonFeedback(CommonButtonFeedback.standard);
                        final authState = context.read<UserAuthBloc>().state;

                        String uid = '';
                        if (authState is EmailAuthenticated) {
                          uid = authState.user.uid;
                        } else if (authState is GoogleAuthenticated) {
                          uid = authState.user.uid;
                        } else if (authState is GuestAuthenticated) {
                          uid = authState.user.uid;
                        }

                        context.read<HomeBloc>().add(FetchUserData(uid));
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// ================= AR1 REWARDS =================
  Future<void> _onRewardsTap(BuildContext context) async {
    if (_rewardFlowActive || !mounted) return;
    final adBloc = context.read<AdBloc>();
    final homeBloc = context.read<HomeBloc>();
    final homeState = homeBloc.state;
    if (homeState is! HomeLoaded) {
      _showRewardStatus(error: true);
      return;
    }

    _rewardFlowActive = true;
    final userId = homeState.userData.userId;

    if (!adBloc.adService.isRewardedReady) {
      final navigator = Navigator.of(context, rootNavigator: true);
      final loadingRoute = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        builder: (_) => PopScope(
          canPop: false,
          child: _rewardPanel(
            title: 'AD REWARDS',
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: HomeFunctionalIcons.color,
                ),
              ),
              const SizedBox(height: 12),
              _rewardMessage('Loading advertisement'),
            ],
          ),
        ),
      );

      bool loaded = false;
      bool failed = false;
      try {
        navigator.push(loadingRoute);
        // The corrected AdService shares the same pending load future
        // with the BLoC, so this is not a second SDK request.
        final load = adBloc.adService.loadRewarded();
        adBloc.add(LoadRewardedAd());
        loaded = await load;
      } catch (error) {
        failed = true;
        debugPrint('Reward ad load failed: $error');
      } finally {
        if (navigator.mounted && loadingRoute.isActive) {
          navigator.removeRoute(loadingRoute);
        }
      }

      if (!mounted) {
        _rewardFlowActive = false;
        return;
      }
      if (failed || !loaded || !adBloc.adService.isRewardedReady) {
        _rewardFlowActive = false;
        _showRewardStatus(error: failed);
        return;
      }
    }

    if (!mounted || ModalRoute.of(this.context)?.isCurrent == false) {
      _rewardFlowActive = false;
      return;
    }
    final latestHomeState = homeBloc.state;
    if (latestHomeState is! HomeLoaded ||
        latestHomeState.userData.userId != userId ||
        homeBloc.isClosed ||
        adBloc.isClosed) {
      _rewardFlowActive = false;
      _showRewardStatus(error: true);
      return;
    }

    bool earned = false;
    bool closed = false;
    bool animated = false;

    void animateRewardIfReady() {
      if (!earned || !closed || animated || !mounted) return;
      if (ModalRoute.of(this.context)?.isCurrent == false) return;
      animated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ModalRoute.of(this.context)?.isCurrent == false) return;
        // Use the screen size only to retain the existing responsive coin size.
        final box = this.context.findRenderObject();
        if (box is! RenderBox || !box.attached || !box.hasSize) return;
        CoinBurstOverlay.show(
          this.context,
          targetKey: _coinIconKey,
          sourceKey: _adRewardsIconKey,
          coinAsset: AppImages.coinMenuIcon,
          coinCount: 12,
          coinSize: (box.size.shortestSide * 0.085)
              .clamp(18.0, 36.0).toDouble(),
          stackFirst: true,
          stackDuration: const Duration(milliseconds: 500),
          baseDuration: const Duration(milliseconds: 550),
          staggerDelay: const Duration(milliseconds: 14),
          onFlightStarted: () {
            if (mounted) playRewardCollectionAudio();
          },
        );
      });
    }

    try {
      adBloc.add(
        ShowRewardedAd(
          onRewardEarned: () {
            if (earned || homeBloc.isClosed) return;
            // Existing IBL reward amount and backend event are unchanged.
            homeBloc.add(IncreaseUserCoins(userId: userId, coins: 200));
            earned = true;
            animateRewardIfReady();
          },
          onAdClosed: () {
            closed = true;
            _rewardFlowActive = false;
            // An ad close without an earned reward does not play a
            // coin animation or sound. A late reward callback still works.
            animateRewardIfReady();
          },
        ),
      );
    } catch (error) {
      _rewardFlowActive = false;
      debugPrint('Reward ad display error: $error');
      if (mounted) {
        _showRewardStatus(error: true);
      }
    }
  }

  /// AR1 — same championship container and gold treatment as other dialogs.
  Widget _rewardPanel({
    required String title,
    required List<Widget> children,
    double bottomPadding = 20,
  }) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: _HomePopupPanel(
        title: title,
        leadingIcon: HomeFunctionalIcons.rewards,
        bottomPadding: bottomPadding,
        children: children,
      ),
    );
  }

  Widget _rewardMessage(String message) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: GoogleFonts.montserrat(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
  }

  Widget _rewardButton(
      String label,
      IconData icon,
      VoidCallback onTap,
      ) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 150,
          height: 44,
          child: Center(
            child: SizedBox(
              width: 150,
              height: 36,
              child: CustomPaint(
                painter: _RewardButtonPainter(),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: const Color(0xFF07182D), size: 20),
                        const SizedBox(width: 7),
                        Text(
                          label,
                          style: GoogleFonts.oxanium(
                            color: const Color(0xFF07182D),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  void _showRewardStatus({required bool error}) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: _HomePopupPanel(
          title: error ? 'Something Went Wrong' : 'AD REWARDS',
          leadingIcon: error ? null : HomeFunctionalIcons.rewards,
          bottomPadding: 12,
          children: [
            if (error) ...[
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.borderGold, size: 32),
              const SizedBox(height: 8),
            ],
            _rewardMessage(error
                ? 'Please try again later'
                : 'No ads available right now\nPlease try again later'),
            const SizedBox(height: 14),
            _HomeRecoveryButton(
              label: 'OK',
              onTap: () {
                playCommonButtonFeedback(CommonButtonFeedback.standard);
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRewardsDialog(BuildContext context) async {
    if (_rewardFlowActive || _rewardDialogOpen) return;
    _rewardDialogOpen = true;
    bool? watch;
    try {
      watch = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        builder: (dialogContext) => _rewardPanel(
          title: 'AD REWARDS',
          bottomPadding: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  AppImages.coinMenuIcon,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 9),
                Text(
                  '200 COINS',
                  style: GoogleFonts.robotoCondensed(
                    color: AppTheme.borderGold,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _rewardMessage('Watch an ad to earn your reward'),
            const SizedBox(height: 4),
            _rewardButton('WATCH AD', Icons.play_arrow_rounded, () {
              playCommonButtonFeedback(CommonButtonFeedback.confirmation);
              Navigator.pop(dialogContext, true);
            }),
            TextButton(
              onPressed: () {
                playCommonButtonFeedback(CommonButtonFeedback.navigation);
                Navigator.pop(dialogContext, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(100, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'CLOSE',
                style: GoogleFonts.oxanium(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      );
    } finally {
      _rewardDialogOpen = false;
    }
    if (watch == true && mounted) {
      await _onRewardsTap(this.context);
    }
  }

  /// ================= EXIT DIALOG =================
  void _showExitGameDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent, // was AppTheme.navyBlue
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: ExitDialog(
            title: 'ARE YOU SURE YOU WANT TO EXIT?',
            useCommonFeedback: true,
            onTapYes: () {
              SystemNavigator.pop();
            },
          ),
        );
      },
    );
  }

  double _measureText(BuildContext context, String text, TextStyle style) {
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

  double _footerSideWidth(BuildContext context, double iconSize) {
    final style = GoogleFonts.oxanium(
      color: HomeFunctionalIcons.color,
      fontSize: 13,
      fontWeight: FontWeight.bold,
    );
    final rule = _measureText(context, 'RULE BOOK', style);
    final exit = _measureText(context, 'EXIT', style);
    return iconSize + 5 + (rule > exit ? rule : exit);
  }

  double _actionsWidth(double width, bool narrow) =>
      (width * (narrow ? .43 : .36)).clamp(180.0, 240.0).toDouble();

  // Natural width of the supplied TopUserBar. Use two rows only when the
  // account controls and actions would otherwise compete for space.
  bool _splitTopBar(BuildContext context, double width, bool narrow,
      bool loading, UserDataEntity? userData) {
    if (width < 460) return true;
    final name = _measureText(
      context,
      loading ? '...' : _homeDisplayName(userData?.userName ?? 'USER'),
      GoogleFonts.oxanium(
        fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: .5,
      ),
    ).clamp(0.0, 132.0).toDouble();
    final coins = _measureText(
      context,
      (userData?.coinWon ?? 0).toString(),
      GoogleFonts.robotoCondensed(
        fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: .3,
      ),
    );
    // Existing spacers, avatar, currency padding, coin and add icon: 163px.
    return width - _actionsWidth(width, narrow) - 12 < (163 + name + coins) * .82;
  }

  // HS1 / F / J: reserve real space for the brand and both controls.
  // On very narrow windows the brand uses a separate row rather than hiding.
  Widget _buildFooter(BuildContext context, {required bool compact}) {
    final iconSize = compact ? 44.0 : 50.0;
    final rule = BottomButton(
      icon: AppImages.ruleBookMenuIcon,
      title: 'RULE BOOK',
      iconSize: iconSize,
      onTap: () {
        playCommonButtonFeedback(CommonButtonFeedback.navigation);
        context.push('/ruleBook');
      },
    );
    final exit = BottomButton(
      icon: AppImages.exitMenuIcon,
      title: 'EXIT',
      iconSize: iconSize,
      onTap: () {
        playCommonButtonFeedback(CommonButtonFeedback.standard);
        _showExitGameDialog(context);
      },
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(10, compact ? 2 : 6, 10, compact ? 4 : 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideWidth = _footerSideWidth(context, iconSize);
          final remaining = constraints.maxWidth - 2 * sideWidth - 16;
          final brand = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 266),
              child: SizedBox(
                height: iconSize,
                child: const _HomeBrand(),
              ),
            ),
          );
          Widget side(Widget button) => SizedBox(
            height: iconSize,
            child: button,
          );

          if (remaining < 120) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: side(rule)),
                    const SizedBox(width: 8),
                    Expanded(child: side(exit)),
                  ],
                ),
                const SizedBox(height: 4),
                brand,
              ],
            );
          }
          return Row(
            children: [
              SizedBox(width: sideWidth, child: side(rule)),
              const SizedBox(width: 8),
              Expanded(child: brand),
              const SizedBox(width: 8),
              SizedBox(width: sideWidth, child: side(exit)),
            ],
          );
        },
      ),
    );
  }

  /// AS1 angular sports banner + unchanged equal-size arena cards.
  Widget _buildArena(
      BuildContext context,
      List<AuctionItem> items, {
        required bool compact,
        required bool twoRows,
      }) {
    // HS7: keep all five equal tiles within the safe available width.
    Widget card(int index, double gap) {
      if (index == items.length) {
        return _PlaySpecialTile(
          locked: true,
          shakeTravel: (gap / 2 - 1).clamp(0.0, 12.0).toDouble(),
          onTap: () {
            playCommonButtonFeedback(CommonButtonFeedback.navigation);
            context.push('/playWithFriends');
          },
        );
      }
      final item = items[index];
      return AuctionCard(
        image: item.image,
        locked: item.locked,
        mode: item.auctionModeEnum,
        // Keep the existing shake inside the available inter-tile gap.
        shakeTravel: (gap / 2 - 1).clamp(0.0, 12.0).toDouble(),
        onTap: () {
          if (!item.locked && item.route.isNotEmpty) {
            playCommonButtonFeedback(CommonButtonFeedback.selection);
            context.push(item.route, extra: item);
          }
        },
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 10 : 12, compact ? 0 : 3, compact ? 10 : 12, 4,
      ),
      child: Column(
        children: [
          // CR1-H: the crown sits in its own reserved 17px area.
          SizedBox(
            height: 47,
            width: 340,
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
                    painter: const _HomeBannerPainter(),
                    child: FractionallySizedBox(
                      widthFactor: .72,
                      heightFactor: .70,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'CHOOSE YOUR ARENA',
                            maxLines: 1,
                            style: GoogleFonts.orbitron(
                              color: const Color(0xFFF4D58B),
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
                Positioned(
                  top: 0,
                  child: const IgnorePointer(
                    child: SizedBox(
                      width: 26,
                      height: 17,
                      child: CustomPaint(painter: _ArenaCrownPainter()),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 11 : 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                if (width <= 0 || height <= 0) {
                  return const SizedBox.shrink();
                }
                final count = items.length + 1;
                final columns = twoRows ? 3 : count;
                // Original 8–12 logical px base gap; reduce each tile by 10%
                // and add up to 6 logical px from the remaining side space.
                final baseGap = (width * .014)
                    .clamp(8.0, 12.0)
                    .clamp(0.0, width / (2 * columns)).toDouble();

                final tileWidth =
                    ((width - baseGap * (columns - 1)) / columns) * 0.90;

                final gap = (baseGap + 6.0)
                    .clamp(0.0, (width - tileWidth * columns) / (columns - 1))
                    .toDouble();

                Widget row(int start, int end) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = start; i < end; i++) ...[
                      if (i != start) SizedBox(width: gap),
                      SizedBox(
                        width: tileWidth,
                        child: card(i, gap),
                      ),
                    ],
                  ],
                );

                // A 3+2 fallback keeps all cards the same size without
                // horizontal scrolling when the device is very narrow.
                if (twoRows) {
                  return Column(
                    children: [
                      Expanded(child: row(0, 3)),
                      SizedBox(height: gap),
                      Expanded(child: row(3, count)),
                    ],
                  );
                }
                return row(0, count);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// HBL2-B: top user/coins and action icons; brand is in the footer.
  Widget _buildTopBar({
    required BuildContext context,
    required bool loading,
    required bool compact,
    required bool narrow,
    UserDataEntity? userData,
  }) {
    final userBar = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: TopUserBar(
        loading: loading,
        userData: userData?.copyWith(
          userName: _homeDisplayName(userData.userName),
        ),
        coinIconKey: _coinIconKey,
        onAddTap: () {
          playCommonButtonFeedback(CommonButtonFeedback.navigation);
          context.push('/shop');
        },
      ),
    );

    Widget action(String icon, String title, VoidCallback onTap, {GlobalKey? iconKey}) {
      return Expanded(
        child: TopActionButton(
          icon: icon,
          title: title,
          onTap: onTap,
          iconSize: compact ? 38 : 50,
          iconKey: iconKey,
        ),
      );
    }

    final actions = Row(
      children: [
        action(AppImages.rewardMenuIcon, 'AD REWARDS', () {
          if (_rewardFlowActive || _rewardDialogOpen) return;
          playCommonButtonFeedback(CommonButtonFeedback.standard);
          _showRewardsDialog(context);
        }, iconKey: _adRewardsIconKey),
        action(AppImages.shopMenuIcon, 'SHOP', () {
          playCommonButtonFeedback(CommonButtonFeedback.navigation);
          context.push('/shop');
        }),
        action(AppImages.settingsMenuIcon, 'SETTINGS', () {
          playCommonButtonFeedback(CommonButtonFeedback.navigation);
          context.push('/settings');
        }),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // PFH2: one compact line of labels; return the saved height to
          // the Expanded arena rather than resizing its tiles.
          final actionHeight = compact ? 44.0 : 52.0;
          if (_splitTopBar(context, constraints.maxWidth, narrow, loading, userData)) {
            // Preserve readable controls / labels on narrow viewports.
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 52, child: userBar),
                const SizedBox(height: 4),
                SizedBox(height: actionHeight, child: actions),
              ],
            );
          }
          final actionsWidth = _actionsWidth(constraints.maxWidth, narrow);
          return SizedBox(
            height: actionHeight,
            child: Row(
              children: [
                Expanded(child: userBar),
                const SizedBox(width: 12),
                SizedBox(width: actionsWidth, child: actions),
              ],
            ),
          );
        },
      ),
    );
  }

}

/// HBL2-B — existing IBL brand and DL1 divider, placed in the footer.
class _HomeBrand extends StatelessWidget {
  const _HomeBrand();

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF4D58B);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/png/ibl_logo_l4.png',
              width: 58,
              height: 58,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'INDIAN BIDDING LEAGUE',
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
                    child: CustomPaint(painter: _BrandDividerPainter()),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'OWN YOUR DREAM TEAM',
                      maxLines: 1,
                      style: GoogleFonts.cinzel(
                        color: gold,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandDividerPainter extends CustomPainter {
  const _BrandDividerPainter();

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
  bool shouldRepaint(covariant _BrandDividerPainter oldDelegate) => false;
}

/// ================= AUCTION CARD =================
class AuctionCard extends StatefulWidget {
  final String image;
  final bool locked;
  final AuctionModeEnum mode;
  final VoidCallback onTap;
  final double shakeTravel;

  const AuctionCard({
    super.key,
    required this.image,
    required this.locked,
    required this.mode,
    required this.onTap,
    this.shakeTravel = 12,
  });

  @override
  State<AuctionCard> createState() => _AuctionCardState();
}

class _AuctionCardState extends State<AuctionCard>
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
    _shakeAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -12, end: 10), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -8, end: 6), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.locked) {
      // Give feedback that this card is locked instead of doing nothing.
      playCommonButtonFeedback(CommonButtonFeedback.unavailable);
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.mode.index;
    final palette = AuctionModePalette.of(widget.mode);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(_shakeAnimation.value *
              (widget.shakeTravel.clamp(0.0, 12.0) / 12), 0),
          child: child,
        ),
        child: _ArenaTileFace(
          palette: palette,
          title: index < 2 ? 'MINI AUCTION' : 'MEGA AUCTION',
          suffix: index.isEven ? 'LITE' : 'PRO',
          detail: index.isEven ? '5 PLAYERS' : '10 PLAYERS',
          icon: Icons.gavel_rounded,
          prestigePiece: _HomeChessPiece.values[index],
          locked: widget.locked,
          onAction: () {
            playCommonButtonFeedback(CommonButtonFeedback.standard);
            AuctionInfoDialog.show(
              context,
              AuctionInfoDialog(
                mode: widget.mode,
                locked: widget.locked,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// PSC1: keep the special room separate from the four existing enum values.
class _PlaySpecialTile extends StatefulWidget {
  final VoidCallback onTap;
  final bool locked;
  final double shakeTravel;

  const _PlaySpecialTile({
    required this.onTap,
    required this.locked,
    required this.shakeTravel,
  });

  @override
  State<_PlaySpecialTile> createState() => _PlaySpecialTileState();
}

class _PlaySpecialTileState extends State<_PlaySpecialTile>
    with SingleTickerProviderStateMixin {
  static const _palette = AuctionModePalette(
    Color(0xFF183B73), Color(0xFF78B5FF), Color(0xFF0B1D3D),
  );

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
    _shakeAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -12, end: 10), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -8, end: 6), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.locked) {
      playCommonButtonFeedback(CommonButtonFeedback.unavailable);
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap();
  }

  void _showInfo() {
    playCommonButtonFeedback(CommonButtonFeedback.standard);

    AuctionInfoDialog.show(
      context,
      AuctionInfoDialog.playSpecial(
        palette: _palette,
        locked: widget.locked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              _shakeAnimation.value *
                  (widget.shakeTravel.clamp(0.0, 12.0) / 12),
              0,
            ),
            child: child,
          ),
          child: _ArenaTileFace(
            palette: _palette,
            title: 'PLAY',
            suffix: 'SPECIAL',
            detail: 'CREATE / JOIN ROOM',
            icon: HomeFunctionalIcons.friends,
            prestigePiece: _HomeChessPiece.king,
            locked: widget.locked,
            special: true,
            onAction: _showInfo,
          ),
        ),
      ),
    );
  }
}

/// HS7: the original tile face is shared by all five cards. Its original
/// fonts, sizes, painter, icon placement and separate footer action remain.
class _ArenaTileFace extends StatelessWidget {
  final AuctionModePalette palette;
  final String title, suffix, detail;
  final IconData icon;
  final bool locked;
  final bool special;
  // HT10: each mode has its own metallic silver chess insignia.
  final _HomeChessPiece prestigePiece;
  final VoidCallback onAction;

  const _ArenaTileFace({
    required this.palette,
    required this.title,
    required this.suffix,
    required this.detail,
    required this.icon,
    required this.locked,
    required this.prestigePiece,
    required this.onAction,
    this.special = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = palette.accent;
    return LayoutBuilder(
      builder: (context, constraints) {
        final short = constraints.maxHeight < 160;
        const infoHeight = 44.0;
        final lockSize = (short ? 19.0 : 25.0)
            .clamp(0.0, constraints.maxWidth * .25)
            .toDouble();
        // HT10: use the existing top inset as the prestige strip. Reserve
        // equal space on both sides, including the top-right lock, so every
        // insignia stays centred and clear of the lock and border.
        final prestigeInset = 7.0 + lockSize + 3.0;
        final prestigeWidth = (constraints.maxWidth - 2 * prestigeInset)
            .clamp(0.0, short ? 34.0 : 38.0)
            .toDouble();
        // Independent slots avoid overlaying the lock, content and action.
        return CustomPaint(
          painter: _HomeTilePainter(palette),
          child: Stack(
            children: [
              if (prestigeWidth > 0)
                Positioned(
                  top: short ? 3 : 4,
                  left: 0,
                  right: 0,
                  height: short ? 12 : 16,
                  child: IgnorePointer(
                    child: Center(
                      child: SizedBox(
                        width: prestigeWidth,
                        height: short ? 12 : 16,
                        child: CustomPaint(
                          painter: _HomePrestigePainter(prestigePiece),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                top: short ? 18 : 24,
                bottom: infoHeight + 4,
                left: 5,
                right: 5,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 126,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: short ? 28 : 46,
                            height: short ? 28 : 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(alpha: .08),
                              border: Border.all(
                                color: accent.withValues(alpha: .65),
                              ),
                            ),
                            child: Icon(
                              icon,
                              size: short ? 18 : 30,
                              color: accent,
                            ),
                          ),
                          SizedBox(height: short ? 3 : 7),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              title,
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.cinzel(
                                color: Colors.white,
                                fontSize: short ? 14 : 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              suffix,
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.russoOne(
                                color: accent,
                                fontSize: short ? 20 : 26,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          Divider(
                            color: accent.withValues(alpha: .4),
                            height: short ? 3 : 5,
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              detail,
                              maxLines: 1,
                              softWrap: false,
                              //style: GoogleFonts.robotoCondensed(
                              style: GoogleFonts.montserrat(
                                color: Colors.white70,
                                fontSize: short ? 11 : 13,
                                //fontWeight: FontWeight.w600,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (locked)
                Positioned(
                  top: 5,
                  right: 7,
                  child: Icon(
                    HomeFunctionalIcons.lock,
                    color: HomeFunctionalIcons.color,
                    size: lockSize,
                    semanticLabel: 'Locked arena',
                  ),
                ),
              Positioned(
                bottom: 1,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAction,
                    child: SizedBox(
                      width: 48,
                      height: infoHeight,
                      child: Icon(
                        HomeFunctionalIcons.info,
                        color: HomeFunctionalIcons.color,
                        size: short ? 20 : 24,
                        semanticLabel: special
                            ? 'Play Special information'
                            : 'Auction information',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LockIcon extends StatelessWidget {
  const LockIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 40,
      backgroundColor: Colors.black54.withValues(alpha: 0.2),
      child: Icon(
        HomeFunctionalIcons.lock,
        color: HomeFunctionalIcons.color,
        size: 48,
      ),
    );
  }
}
/// ================= LOCK ICON =================


/// ================= INFO ICON =================
class InfoIcon extends StatelessWidget {
  final bool isLocked;
  final void Function()? onTap;

  const InfoIcon({super.key, required this.isLocked, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: Colors.black54.withValues(alpha: 0.2),
        child: Icon(HomeFunctionalIcons.info, color: HomeFunctionalIcons.color, size: 18),
      ),
    );
  }
}

/// ================= TOP BUTTON =================
class TopActionButton extends StatelessWidget {
  final String icon;
  final String title;
  final double iconSize;
  final VoidCallback? onTap;
  final GlobalKey? iconKey;

  const TopActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.iconSize,
    this.onTap,
    this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = switch (title) {
      'PLAY SPECIAL' => HomeFunctionalIcons.friends,
      'AD REWARDS' => HomeFunctionalIcons.rewards,
      'SHOP' => HomeFunctionalIcons.shop,
      _ => HomeFunctionalIcons.settings,
    };
    final glyphSize = iconSize == 38
        ? 27.0
        : iconSize == 50
        ? 35.0
        : iconSize * .76;

    // PFH2: scale the equally sized labels only when necessary. Keep all
    // three visible glyphs the same size and the entire control tappable.
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 80,
          height: glyphSize + 17,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                key: iconKey,
                dimension: glyphSize,
                child: Icon(
                  glyph,
                  size: glyphSize,
                  color: HomeFunctionalIcons.color,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 15,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final label in {
                        'AD REWARDS', 'SHOP', 'SETTINGS', title,
                      })
                        Visibility(
                          visible: label == title,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: GoogleFonts.oxanium(
                              color: HomeFunctionalIcons.color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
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
    );
  }
}

/// ================= BOTTOM BUTTON =================
class BottomButton extends StatelessWidget {
  final String icon;
  final String title;
  final double opacity;
  final double iconSize;
  final void Function()? onTap;

  const BottomButton({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.opacity = 1,
    this.iconSize = 50,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = title == 'EXIT'
        ? Alignment.centerRight
        : Alignment.centerLeft;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        // F: reserve the same natural size for both entire icon-label
        // groups, not just the label. The visible icon and label are
        // always adjacent, with the original 5px layout gap.
        child: Stack(
          alignment: alignment,
          children: [
            for (final label in {'RULE BOOK', 'EXIT', title})
              Visibility(
                visible: title == label,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: Icon(
                        label == 'RULE BOOK'
                            ? HomeFunctionalIcons.ruleBook
                            : HomeFunctionalIcons.exit,
                        size: iconSize * .76,
                        color: HomeFunctionalIcons.color,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: GoogleFonts.oxanium(
                        color: HomeFunctionalIcons.color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// ================= LOADING OVERLAY =================
class GameLoadingOverlay extends StatelessWidget {
  const GameLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      ),
    );
  }
}

/// ================= ERROR OVERLAY =================
class GameErrorOverlay extends StatefulWidget {
  // Retain the public constructor for existing callers; never display raw
  // server/exception text to users.
  final String message;
  final VoidCallback onRetry;

  const GameErrorOverlay({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  State<GameErrorOverlay> createState() => _GameErrorOverlayState();
}

class _GameErrorOverlayState extends State<GameErrorOverlay> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    // Preserve the original protection against interacting with an unloaded
    // Home screen. Outside tap dismisses the ordinary error pop-up, leaving
    // a safe reload affordance instead of enabling unavailable actions.
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ModalBarrier(
            color: Colors.black.withValues(alpha: _dismissed ? .50 : .70),
            dismissible: !_dismissed,
            onDismiss: _dismissed ? null : () => setState(() => _dismissed = true),
            semanticsLabel: 'Dismiss error',
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: _dismissed
                    ? _HomeRecoveryButton(label: 'RELOAD', onTap: widget.onRetry)
                    : Listener(
                  behavior: HitTestBehavior.opaque,
                  child: _HomePopupPanel(
                    title: 'Something Went Wrong',
                    bottomPadding: 12,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          color: AppTheme.borderGold, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        'Please reload to try again',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _HomeRecoveryButton(
                        label: 'RELOAD',
                        onTap: widget.onRetry,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A/I: the 14 logical px outer padding is outside the scale-down content.
/// Preserve HN2, championship container geometry and the approved fonts.
class _HomePopupPanel extends StatelessWidget {
  final String title;
  final IconData? leadingIcon;
  final double bottomPadding;
  final List<Widget> children;

  const _HomePopupPanel({
    required this.title,
    this.leadingIcon,
    this.bottomPadding = 20,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ChampionshipInfoPainter(AppTheme.borderGold),
    child: Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bottomPadding),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 298,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 260,
                height: 32,
                child: CustomPaint(
                  painter: _InfoTitlePainter(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (leadingIcon != null) ...[
                              Icon(leadingIcon,
                                  color: HomeFunctionalIcons.color, size: 22),
                              const SizedBox(width: 9),
                            ],
                            Text(
                              title.toUpperCase(),
                              style: GoogleFonts.cinzel(
                                color: AppTheme.borderGold,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// EP1 / CB1: 34px visible plate, 44px nominal touch height.
/// The caller owns the one approved H feedback call.
class _HomeRecoveryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HomeRecoveryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 120,
        height: 44,
        child: Center(
          child: SizedBox(
            width: 120,
            height: 34,
            child: CustomPaint(
              painter: _RewardButtonPainter(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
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
    ),
  );
}

// H2: Cricket Arena background.
class _CricketArenaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w <= 0 || h <= 0) return;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF071427), Color(0xFF153550), Color(0xFF07182D)],
    ).createShader(rect));
    for (final x in [w * .09, w * .91]) {
      final center = Offset(x, h * .26);
      final glow = Rect.fromCircle(center: center, radius: h * .23);
      canvas.drawRect(glow, Paint()..shader = const RadialGradient(
        colors: [Color(0x337CB8E8), Color(0x007CB8E8)],
      ).createShader(glow));
      canvas.drawLine(center, Offset(x, h * .53), Paint()
        ..color = const Color(0xFF49647B).withValues(alpha: .45)..strokeWidth = 2);
      final lamp = h * .019;
      for (int row = 0; row < 2; row++) {
        for (int col = 0; col < 4; col++) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(
              x + (col - 2) * lamp * 1.3, center.dy + (row - 1) * lamp,
              lamp, lamp * .65), const Radius.circular(1)),
              Paint()..color = const Color(0xFFB8D9F4).withValues(alpha: .55));
        }
      }
    }
    for (int i = 0; i < 5; i++) {
      final y = h * (.48 + i * .055);
      final stand = Path()..moveTo(0, y)..quadraticBezierTo(w / 2, y + h * .24, w, y);
      canvas.drawPath(stand, Paint()..color = const Color(0xFF64839C).withValues(alpha: .13)
        ..style = PaintingStyle.stroke..strokeWidth = h * .012);
    }
    final field = Rect.fromCenter(center: Offset(w / 2, h * 1.09), width: w * 1.4, height: h * .58);
    canvas.drawOval(field, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF153B38), Color(0xFF071B24)],
    ).createShader(field));
    canvas.drawOval(field.deflate(h * .025), Paint()..color = const Color(0xFF789A85).withValues(alpha: .12)
      ..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawRect(rect, Paint()..color = const Color(0xFF061225).withValues(alpha: .20));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _CricketArenaPainter oldDelegate) => false;
}

/// AS1 — compact angular sports banner, without projecting wings.
class _HomeBannerPainter extends CustomPainter {
  const _HomeBannerPainter();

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
  bool shouldRepaint(covariant _HomeBannerPainter oldDelegate) => false;
}

/// CR1: compact metallic-gold crown above the AS1 banner.
class _ArenaCrownPainter extends CustomPainter {
  const _ArenaCrownPainter();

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
            Color(0xFFFFE8A8),
            Color(0xFFD4AF37),
            Color(0xFFB1812D),
          ],
        ).createShader(const Rect.fromLTWH(0, 0, 20, 14)),
    );
    canvas.drawPath(
      crown,
      Paint()
        ..color = const Color(0xFFF4D58B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    );

    final highlight = Paint()..color = const Color(0xFFFFE8A8);
    canvas.drawCircle(const Offset(10, 1), 0.9, highlight);
    canvas.drawCircle(const Offset(1.3, 3.2), 0.65, highlight);
    canvas.drawCircle(const Offset(18.7, 3.2), 0.65, highlight);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3.8, 12, 12.4, 2),
        const Radius.circular(0.5),
      ),
      Paint()..color = const Color(0xFFF4D58B),
    );
    // A miniature, contrasting auction gavel on the gold face.
    canvas.save();
    canvas.translate(10, 8.0);
    canvas.rotate(-0.60);
    final gavelInk = Paint()..color = const Color(0xFF082F5D);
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
  bool shouldRepaint(covariant _ArenaCrownPainter oldDelegate) => false;
}

/// HT10 — original metallic-silver chess silhouettes in mode order.
enum _HomeChessPiece { knight, bishop, rook, queen, king }

/// Paint the silhouettes directly, so no chess font or image assets are
/// required and no device can substitute coloured chess emoji.
class _HomePrestigePainter extends CustomPainter {
  final _HomeChessPiece piece;

  const _HomePrestigePainter(this.piece);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const reference = 20.0;
    final sx = size.width / reference;
    final sy = size.height / reference;
    final scale = sx < sy ? sx : sy;

    canvas.save();
    canvas.translate(
      (size.width - reference * scale) / 2,
      (size.height - reference * scale) / 2,
    );
    canvas.scale(scale);

    final silver = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF8FAFF),
          Color(0xFFC4CBD6),
          Color(0xFF8E9BAD),
          Color(0xFFE1E7EF),
        ],
        stops: [0.0, .38, .60, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, reference, reference));

    late final Path silhouette;
    switch (piece) {
      case _HomeChessPiece.knight:
      // Horse profile: pointed ears, curved neck and pronounced muzzle.
        final horse = Path()
          ..moveTo(5, 16)
          ..cubicTo(6, 13.3, 7.5, 11.3, 10.6, 8.3)
          ..lineTo(7.4, 9.4)
          ..lineTo(5.2, 11.2)
          ..lineTo(2.8, 9.1)
          ..lineTo(7.5, 4.1)
          ..lineTo(7.4, 1.0)
          ..lineTo(10.1, 3.1)
          ..lineTo(12.2, 1.6)
          ..lineTo(12.7, 4.0)
          ..cubicTo(16.9, 6.1, 17.4, 11.3, 15.2, 16)
          ..close();
        final eye = Path()
          ..addOval(Rect.fromCircle(
            center: const Offset(8.3, 6.0), radius: .72,
          ));
        silhouette = Path.combine(PathOperation.difference, horse, eye);
        break;
      case _HomeChessPiece.bishop:
      // Mitre with a diagonal cut and tapered base.
        final mitre = Path()
          ..moveTo(5.0, 16)
          ..quadraticBezierTo(8.5, 12.7, 7.8, 10.9)
          ..cubicTo(3.9, 9.1, 5.3, 5.5, 10, 1.0)
          ..cubicTo(14.7, 5.5, 16.1, 9.1, 12.2, 10.9)
          ..quadraticBezierTo(11.5, 12.7, 15.0, 16)
          ..close();
        final slash = Path()
          ..moveTo(10.7, 3.0)
          ..lineTo(14.8, 6.6)
          ..lineTo(13.7, 7.7)
          ..lineTo(9.6, 4.1)
          ..close();
        silhouette = Path.combine(PathOperation.difference, mitre, slash);
        break;
      case _HomeChessPiece.rook:
      // Three battlements distinguish the castle-shaped rook.
        silhouette = Path()
          ..moveTo(3, 2)
          ..lineTo(6, 2)
          ..lineTo(6, 5)
          ..lineTo(8.5, 5)
          ..lineTo(8.5, 2)
          ..lineTo(11.5, 2)
          ..lineTo(11.5, 5)
          ..lineTo(14, 5)
          ..lineTo(14, 2)
          ..lineTo(17, 2)
          ..lineTo(17, 7.2)
          ..lineTo(14.2, 10)
          ..lineTo(14.2, 13)
          ..lineTo(16, 16)
          ..lineTo(4, 16)
          ..lineTo(5.8, 13)
          ..lineTo(5.8, 10)
          ..lineTo(3, 7.2)
          ..close();
        break;
      case _HomeChessPiece.queen:
      // Five pointed crown and a flared pedestal.
        silhouette = Path()
          ..moveTo(4.0, 16)
          ..quadraticBezierTo(8.2, 12.1, 6.3, 10.1)
          ..lineTo(2.0, 3.1)
          ..lineTo(5.9, 6.0)
          ..lineTo(6.1, 2.0)
          ..lineTo(8.5, 5.7)
          ..lineTo(10.0, .8)
          ..lineTo(11.5, 5.7)
          ..lineTo(13.9, 2.0)
          ..lineTo(14.1, 6.0)
          ..lineTo(18.0, 3.1)
          ..lineTo(13.7, 10.1)
          ..quadraticBezierTo(11.8, 12.1, 16.0, 16)
          ..close();
        break;
      case _HomeChessPiece.king:
      // Cross on the crown, broad shoulders and royal pedestal.
        silhouette = Path()
          ..moveTo(4.0, 16)
          ..quadraticBezierTo(7.9, 13.0, 7.0, 11.0)
          ..cubicTo(1.9, 10.2, 3.0, 5.9, 8.7, 7.0)
          ..lineTo(8.7, 4.8)
          ..lineTo(6.3, 4.8)
          ..lineTo(6.3, 2.7)
          ..lineTo(8.7, 2.7)
          ..lineTo(8.7, .5)
          ..lineTo(11.3, .5)
          ..lineTo(11.3, 2.7)
          ..lineTo(13.7, 2.7)
          ..lineTo(13.7, 4.8)
          ..lineTo(11.3, 4.8)
          ..lineTo(11.3, 7.0)
          ..cubicTo(17.0, 5.9, 18.1, 10.2, 13.0, 11.0)
          ..quadraticBezierTo(12.1, 13.0, 16.0, 16)
          ..close();
        break;
    }

    canvas.drawPath(silhouette, silver);

    // Same reference height and base width for all five chess pieces.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3, 16.3, 14, 1.2),
        const Radius.circular(.5),
      ),
      silver,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 17.8, 16, 1.5),
        const Radius.circular(.65),
      ),
      silver,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HomePrestigePainter oldDelegate) =>
      oldDelegate.piece != piece;
}

class _HomeTilePainter extends CustomPainter {
  final AuctionModePalette palette;
  const _HomeTilePainter(this.palette);
  Color get base => palette.base;
  Color get accent => palette.accent;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 2 || h < 2) return;
    final c = (size.shortestSide * .25).clamp(1.0, 10.0).toDouble();
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, palette.dark])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    if (size.shortestSide >= 34) {
      final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
        ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
      canvas.drawPath(corners, p..strokeWidth = 2);
    }
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.palette != palette;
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

/// I — approved HN2 header for Ad Rewards.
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
