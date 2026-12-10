import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/vibtration/vibration_service.dart';
import 'package:hinges_frontend/features/home/presentation/widgets/top_user_bar.dart';
import 'package:hinges_frontend/features/login/presentation/widgets/shared_decorations.dart';
//import 'package:shared_preferences/shared_preferences.dart';
//import '../../../../core/di/dependency_injection.dart';
import '../../../../core/di/dependency_injection.dart' as di;
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../ads/bloc/ad_bloc.dart';
import '../../../ads/bloc/ad_event.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';

//import '../../../../core/utils/audio_manager.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../game/presentation/widgets/exit_dialog.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../../login/presentation/widgets/mandala_background.dart';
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
  /// Marks the CurrencyBar's on-screen position so the coin-burst
  /// animation knows exactly where to fly the coins to.
  final GlobalKey _currencyBarKey = GlobalKey();
  final vibrationService = di.sl<IVibrationService>();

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
    final size = MediaQuery.of(context).size;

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
          child: MandalaBackground(
            backGroundColor: AppTheme.deepNavy,
            mandalaOpacity: 0.15,
            dotCircleOpacity: 0.15,
            child: Stack(
              children: [
                // IBL background watermark
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: 0.04,
                        child: Image.asset(
                          AppImages.indianBiddingLeague,
                          height: size.height * 0.85,
                          width: size.width * 0.65,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
                Scaffold(
                  backgroundColor: Colors.transparent,
                  body: Column(
                    children: [
                      _buildTopBar(
                        context: context,
                        loading: isLoading,
                        userData: userData,
                      ),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            StarLine(
                              content: 'CHOOSE YOUR ARENA',
                              fontSize: 18,
                            ),
                            const SizedBox(height: 5),
                            Transform.translate(
                              offset: const Offset(0, 10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Row(
                                  spacing: 16,
                                  children: auctionItems.map((item) {
                                    return Expanded(
                                      child: AuctionCard(
                                        image: item.image,
                                        locked: item.locked,
                                        mode: item.auctionModeEnum,
                                        onTap: () {
                                          playSoundFromList(8);
                                          if (!item.locked &&
                                              item.route.isNotEmpty) {
                                            context.push(item.route, extra: item);
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            BottomButton(
                              icon: AppImages.ruleBookMenuIcon,
                              title: "RULE BOOK",
                              onTap: () async {
                                playSoundFromList(8);
                                context.push('/ruleBook');
                              },
                            ),
                            BottomButton(
                              icon: AppImages.exitMenuIcon,
                              title: "EXIT",
                              onTap: () {
                                playSoundFromList(4);
                                _showExitGameDialog(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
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

  /// ================= REWARDS =================
  void _onRewardsTap(BuildContext context) {
    final adBloc = context.read<AdBloc>();
    final homeBloc = context.read<HomeBloc>();
    final homeState = homeBloc.state;

    if (homeState is! HomeLoaded) {
      return;
    }

    final userId = homeState.userData.userId;

    if (!adBloc.adService.isRewardedReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ad is still loading, try again in a moment.'),
        ),
      );
      // Make sure a load is in flight so it's ready next tap.
      adBloc.add(LoadRewardedAd());
      return;
    }

    adBloc.add(
      ShowRewardedAd(
        onRewardEarned: () {
          // Increase user coins after ad is watched
          homeBloc.add(IncreaseUserCoins(userId: userId, coins: 200));

          // Fly coins from the middle of the screen into the CurrencyBar.
          // Guard with `mounted` since this callback fires asynchronously
          // (after the user finishes watching the ad), so the HomeScreen
          // could theoretically be gone by the time it runs.
        },
        onAdClosed: () {
          if (!mounted) return;
          final size = MediaQuery.of(context).size;
          CoinBurstOverlay.show(
            context,
            targetKey: _currencyBarKey,
            startPosition: Offset(size.width / 1.5, size.height / 1.5),
            coinAsset: AppImages.coinMenuIcon,
            coinCount: 12,
          );
          // Optional: anything you want to run once the ad is dismissed.
        },
      ),
    );
  }

  /// ================= REWARDS DIALOG =================
  void _showRewardsDialog(BuildContext context) {
    final size = MediaQuery.of(context).size;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Container(
            width: size.width * 0.44,
            constraints: BoxConstraints(maxHeight: size.height * 0.70),
            decoration: BoxDecoration(
              color: const Color(0xff082F5D),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.borderGold, width: 1.5),
            ),
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'EARN REWARDS',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.rajdhani(
                            color: AppTheme.borderGold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Image.asset(
                        AppImages.watchAds,
                        height: size.height * 0.17,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(AppImages.coinMenuIcon, width: 24),
                          const SizedBox(width: 8),
                          Text(
                            '200 COINS',
                            style: GoogleFonts.rajdhani(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () {
                          playTap();
                          Navigator.pop(dialogContext);
                          _onRewardsTap(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xffD8A326),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xffF5D46A), width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.play_arrow, color: Color(0xff082F5D), size: 20),
                              const SizedBox(width: 6),
                              Text(
                                'WATCH AD',
                                style: GoogleFonts.rajdhani(
                                  color: const Color(0xff082F5D),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () {
                      playVibrateOnly(duration: 10);
                      Navigator.pop(dialogContext);
                    },
                    child: Image.asset(AppImages.cancel, width: 30),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
            onTapYes: () {
              SystemNavigator.pop();
            },
          ),
        );
      },
    );
  }

  /// ================= TOP BAR =================
  Widget _buildTopBar({
    required BuildContext context,
    required bool loading,
    UserDataEntity? userData,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TopUserBar(
            loading: loading,
            userData: userData,
            currencyBarKey: _currencyBarKey,
            onAddTap: () {
              playTap();
              context.push('/shop');
            },
          ),

          /// ACTION BUTTONS
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 80,
                child: TopActionButton(
                  icon: AppImages.rewardMenuIcon,
                  title: 'AD REWARDS',
                  onTap: () {
                    playSoundFromList(8);
                    _showRewardsDialog(context);
                  },
                  iconSize: 40,
                ),
              ),
              SizedBox(
                width: 80,
                child: TopActionButton(
                  icon: AppImages.shopMenuIcon,
                  title: 'SHOP',
                  onTap: () {
                    playSoundFromList(8);
                    context.push('/shop');
                  },
                  iconSize: 40,
                ),
              ),
              SizedBox(
                width: 80,
                child: TopActionButton(
                  icon: AppImages.settingsMenuIcon,
                  title: 'SETTINGS',
                  onTap: () {
                    playSoundFromList(8);
                    context.push('/settings');
                  },
                  iconSize: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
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
      //HapticFeedback.mediumImpact();
      playVibrateOnly(duration: 50);
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

   // return InkWell(
    //  onTap: _handleTap,
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              height: size.height * 0.4,
              child: FittedBox(
                fit: BoxFit.contain,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(widget.image, height: 400, fit: BoxFit.contain),
                    if (widget.locked)
                      const Positioned(top: 12, right: 12, child: LockIcon()),
                  ],
                ),
              ),
            ),

            Positioned(
              bottom: 0,
              child: InfoIcon(
                isLocked: widget.locked,
                onTap: () {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierColor: Colors.black.withValues(alpha: 0.7),
                    builder: (context) {
                      return Dialog(
                       // backgroundColor: AppTheme.navyBlue,
                        backgroundColor: Colors.transparent,
                        insetPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: AuctionInfoDialog(mode: widget.mode),
                      );
                    },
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
class LockIcon extends StatelessWidget {
  const LockIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 40,
      backgroundColor: Colors.black54.withValues(alpha: 0.2),
      child: const Icon(
        Icons.lock,
        color: Colors.amber,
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
        child: Icon(Icons.info_outline, color: AppTheme.borderGold, size: 18),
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

  const TopActionButton({
    super.key,
    required this.icon,
    required this.title,
    required this.iconSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Image.asset(icon, width: iconSize),
          Text(
            title,
            style: GoogleFonts.rajdhani(
              color: AppTheme.borderGold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= BOTTOM BUTTON =================
class BottomButton extends StatelessWidget {
  final String icon;
  final String title;
  final double opacity;
  final void Function()? onTap;

  const BottomButton({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.opacity = 1,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Image.asset(icon, width: 50, height: 50, fit: BoxFit.contain),

          const SizedBox(width: 5),
          Text(
            title,
            style: GoogleFonts.roboto(
              color: AppTheme.borderGold,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: Colors.red, size: 60),
              const SizedBox(height: 10),
              Text(
                "CONNECTION LOST",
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
              ElevatedButton(onPressed: onRetry, child: const Text("RETRY")),
            ],
          ),
        ),
      ),
    );
  }
}
