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

/// Z — each auction mode owns a palette. Reuse this palette in its flow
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

/// X — canonical Home icons. Shared functions use gold, not arena tint.
class HomeFunctionalIcons {
  HomeFunctionalIcons._();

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
                        final twoColumns = constraints.maxWidth < 480 ||
                            constraints.maxHeight > constraints.maxWidth;
                        final compact = constraints.maxHeight < 360 || narrow;

                        // Preserve the landscape layout on phones. On an
                        // unusually short or narrow window, allow scrolling
                        // instead of clipping the content or hit targets.
                        final minimumHeight = twoColumns
                            ? 540.0
                            : (narrow ? 336.0 : 284.0);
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
                                  twoColumns: twoColumns,
                                  narrow: narrow,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 8 : 12,
                                  vertical: compact ? 2 : 8,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, footerConstraints) {
                                    final footerIconSize =
                                    compact ? 44.0 : 50.0;
                                    // HBL2-B: reserve enough horizontal space
                                    // for the unchanged side controls.
                                    double buttonWidth(String label) {
                                      final painter = TextPainter(
                                        text: TextSpan(
                                          text: label,
                                          style: GoogleFonts.oxanium(
                                            color: HomeFunctionalIcons.color,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        maxLines: 1,
                                        textDirection: Directionality.of(context),
                                        textScaler: MediaQuery.textScalerOf(context),
                                      )..layout();
                                      final width =
                                          footerIconSize + 5 + painter.width;
                                      painter.dispose();
                                      return width;
                                    }

                                    final ruleWidth = buttonWidth('RULE BOOK');
                                    final exitWidth = buttonWidth('EXIT');
                                    final sideWidth = ruleWidth > exitWidth
                                        ? ruleWidth
                                        : exitWidth;
                                    final brandWidth =
                                    (footerConstraints.maxWidth -
                                        2 * (sideWidth + 10))
                                        .clamp(0.0, 266.0)
                                        .toDouble();

                                    // Positioned branding contributes no
                                    // height: original Row sizes the footer.
                                    return Stack(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: BottomButton(
                                                icon: AppImages.ruleBookMenuIcon,
                                                title: "RULE BOOK",
                                                iconSize: compact ? 44 : 50,
                                                onTap: () async {
                                                  playCommonButtonFeedback(CommonButtonFeedback.navigation);
                                                  context.push('/ruleBook');
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: BottomButton(
                                                icon: AppImages.exitMenuIcon,
                                                title: "EXIT",
                                                iconSize: compact ? 44 : 50,
                                                onTap: () {
                                                  playCommonButtonFeedback(CommonButtonFeedback.standard);
                                                  _showExitGameDialog(context);
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (brandWidth > 0)
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: Center(
                                                child: SizedBox(
                                                  width: brandWidth,
                                                  child: const _HomeBrand(),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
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
      _showRewardStatus('Something went wrong. Please try again later.');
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
              _rewardMessage('Loading advertisement...'),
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
        _showRewardStatus(
          failed
              ? 'Something went wrong. Please try again later.'
              : 'No ads available right now. Please try again later.',
        );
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
      _showRewardStatus('Something went wrong. Please try again later.');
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
        _showRewardStatus('Something went wrong. Please try again later.');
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
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 330,
          child: CustomPaint(
            painter: _ChampionshipInfoPainter(AppTheme.borderGold),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, bottomPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 260,
                    height: 32,
                    child: CustomPaint(
                      painter: _InfoTitlePainter(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  HomeFunctionalIcons.rewards,
                                  color: HomeFunctionalIcons.color,
                                  size: 22,
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  title,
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

  void _showRewardStatus(String message) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (dialogContext) => _rewardPanel(
        title: 'AD REWARDS',
        bottomPadding: 12,
        children: [
          _rewardMessage(message),
          const SizedBox(height: 14),
          _rewardButton('OK', Icons.check_rounded, () {
            playCommonButtonFeedback(CommonButtonFeedback.standard);
            Navigator.pop(dialogContext);
          }),
        ],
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
                'CANCEL',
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
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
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

  /// AS1 angular sports banner + unchanged equal-size arena cards.
  Widget _buildArena(
      BuildContext context,
      List<AuctionItem> items, {
        required bool compact,
        required bool twoColumns,
        required bool narrow,
      }) {
    final gap = compact ? 10.0 : 22.0;

    Widget card(AuctionItem item) {
      return AuctionCard(
        image: item.image,
        locked: item.locked,
        mode: item.auctionModeEnum,
        onTap: () {
          if (!item.locked && item.route.isNotEmpty) {
            playCommonButtonFeedback(CommonButtonFeedback.selection);
            context.push(item.route, extra: item);
          }
        },
      );
    }

    Widget cardRow(List<AuctionItem> rowItems) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rowItems.length; i++) ...[
            if (i != 0) SizedBox(width: gap),
            Expanded(child: card(rowItems[i])),
          ],
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 20, compact ? 5 : 14, compact ? 12 : 20, 0,
      ),
      child: Column(
        children: [
          // CR1-H: wide screens use the unused centre of the header.
          // Narrow screens reserve the crown's height here, reclaimed
          // from the existing empty header spacer (see _buildTopBar).
          SizedBox(
            height: narrow ? 47 : 30,
            width: 340,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: narrow ? 17 : 0,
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
                  top: narrow ? 0 : -17,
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
          SizedBox(height: compact ? 5 : 8),
          Expanded(
            child: Center(
              child: FractionallySizedBox(
                widthFactor: compact ? 1 : .90,
                heightFactor: compact ? 1 : .90,
                child: twoColumns
                    ? Column(
                  children: [
                    Expanded(child: cardRow(items.sublist(0, 2))),
                    SizedBox(height: gap),
                    Expanded(child: cardRow(items.sublist(2, 4))),
                  ],
                )
                    : cardRow(items),
              ),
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
        userData: userData,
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
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 16),
      child: narrow
          ? Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Reclaim 17 px of otherwise empty space for the crown:
          // 33 spacer + 17 crown = the original 50 px spacer.
          const SizedBox(height: 33),
          SizedBox(
            height: 54,
            child: Row(
              children: [
                Expanded(flex: 5, child: userBar),
                const SizedBox(width: 8),
                Expanded(flex: 4, child: actions),
              ],
            ),
          ),
        ],
      )
          : SizedBox(
        height: compact ? 58 : 68,
        child: Row(
          children: [
            Expanded(flex: 32, child: userBar),
            const SizedBox(width: 6),
            // Keep the original centre reservation; branding is below.
            const Expanded(flex: 36, child: SizedBox.shrink()),
            const SizedBox(width: 6),
            Expanded(
              flex: 32,
              child: Align(
                alignment: Alignment.centerRight,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: actions,
                ),
              ),
            ),
          ],
        ),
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

  const AuctionCard({
    super.key,
    required this.image,
    required this.locked,
    required this.mode,
    required this.onTap,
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
    final accent = palette.accent;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: child,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final short = constraints.maxHeight < 160;
            const infoHeight = 44.0;
            final lockSize = short ? 19.0 : 25.0;
            // An independent top strip and bottom info hit area avoid
            // collisions between the lock, title and info button.
            return CustomPaint(
              painter: _HomeTilePainter(palette),
              child: Stack(
                children: [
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
                                  Icons.gavel_rounded,
                                  size: short ? 18 : 30,
                                  color: accent,
                                ),
                              ),
                              SizedBox(height: short ? 3 : 7),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  index < 2 ? 'MINI AUCTION' : 'MEGA AUCTION',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: GoogleFonts.cinzel(
                                    color: Colors.white,
                                    fontSize: short ? 12.5 : 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                index.isEven ? 'LITE' : 'PRO',
                                maxLines: 1,
                                style: GoogleFonts.russoOne(
                                  color: accent,
                                  fontSize: short ? 20 : 26,
                                  letterSpacing: 2,
                                ),
                              ),
                              Divider(
                                color: accent.withValues(alpha: .4),
                                height: short ? 3 : 5,
                              ),
                              Text(
                                index.isEven ? '5 PLAYERS' : '10 PLAYERS',
                                maxLines: 1,
                                style: GoogleFonts.robotoCondensed(
                                  color: Colors.white70,
                                  fontSize: short ? 11 : 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.locked)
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
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.standard);
                          showDialog(
                            context: context,
                            barrierDismissible: true,
                            barrierColor: Colors.black.withValues(alpha: .7),
                            builder: (context) => Dialog(
                              backgroundColor: Colors.transparent,
                              insetPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AuctionInfoDialog(mode: widget.mode),
                              ),
                            ),
                          );
                        },
                        child: SizedBox(
                          width: 48,
                          height: infoHeight,
                          child: Icon(
                            HomeFunctionalIcons.info,
                            color: HomeFunctionalIcons.color,
                            size: short ? 20 : 24,
                            semanticLabel: 'Auction information',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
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
    final glyph = title == 'AD REWARDS'
        ? HomeFunctionalIcons.rewards
        : title == 'SHOP'
        ? HomeFunctionalIcons.shop
        : HomeFunctionalIcons.settings;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 80,
        height: iconSize + 16,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                key: iconKey,
                width: iconSize,
                height: iconSize,
                child: Icon(
                  glyph,
                  size: iconSize * .76,
                  color: HomeFunctionalIcons.color,
                ),
              ),
              Stack(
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
        // Y: reserve the same natural size for both entire icon-label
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
class GameErrorOverlay extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const GameErrorOverlay({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, color: Colors.red, size: 60),
                    const SizedBox(height: 10),
                    Text(
                      "CONNECTION LOST",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.borderGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: onRetry,
                      child: const Text("RETRY"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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

class _HomeTilePainter extends CustomPainter {
  final AuctionModePalette palette;
  const _HomeTilePainter(this.palette);
  Color get base => palette.base;
  Color get accent => palette.accent;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 2 || h < 2) return;
    const c = 10.0;
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, palette.dark])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, p..strokeWidth = 2);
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

/// W — approved HN2 header for Ad Rewards.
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

    // W: slim upper and lower inset rails.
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
