import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/vibtration/vibration_service.dart';
import 'package:hinges_frontend/features/home/presentation/widgets/top_user_bar.dart';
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
                  body: Column(
                    children: [
                      _buildTopBar(
                        context: context,
                        loading: isLoading,
                        userData: userData,
                      ),

                      Expanded(
                        child: LayoutBuilder(builder: (context, constraints) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 30,
                                  width: 340,
                                  child: CustomPaint(
                                    painter: _HomeBannerPainter(),
                                    child: Center(child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text('CHOOSE YOUR ARENA', style: GoogleFonts.orbitron(
                                          color: const Color(0xFFF4D58B), fontSize: 15,
                                          fontWeight: FontWeight.w700, letterSpacing: 1)),
                                    )),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(child: Center(child: FractionallySizedBox(
                                    widthFactor: 0.9,
                                    heightFactor: 0.9,
                                    child: Row(
                                      spacing: 22,
                                      children: auctionItems.map((item) => Expanded(
                                        child: AuctionCard(
                                          image: item.image, locked: item.locked, mode: item.auctionModeEnum,
                                          onTap: () {
                                            playSoundFromList(8);
                                            if (!item.locked && item.route.isNotEmpty) {
                                              context.push(item.route, extra: item);
                                            }
                                          },
                                        ),
                                      )).toList(),
                                    )))),
                              ],
                            ),
                          );
                        }),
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
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .7),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 300,
            child: CustomPaint(
              painter: _ChampionshipInfoPainter(AppTheme.borderGold),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 240, height: 32,
                        child: CustomPaint(painter: _InfoTitlePainter(),
                            child: Center(child: Text('EARN REWARDS',
                                style: GoogleFonts.cinzel(color: AppTheme.borderGold,
                                    fontSize: 17, fontWeight: FontWeight.w800))))),
                    const SizedBox(height: 9),
                    Container(width: 52, height: 52,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                            color: AppTheme.borderGold.withValues(alpha: .06),
                            border: Border.all(color: AppTheme.borderGold.withValues(alpha: .5))),
                        child: Icon(Icons.ondemand_video_outlined,
                            color: AppTheme.borderGold, size: 32)),
                    const SizedBox(height: 8),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(width: 28, height: 28,
                          child: CustomPaint(painter: _ProfileCoinPainter())),
                      const SizedBox(width: 9),
                      Text('200 COINS', style: GoogleFonts.robotoCondensed(
                          color: AppTheme.borderGold, fontSize: 23,
                          fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 5),
                    Text('WATCH AN AD TO CLAIM YOUR REWARD',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.rajdhani(color: Colors.white70,
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 9),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        playTap();
                        Navigator.pop(dialogContext);
                        _onRewardsTap(context);
                      },
                      child: SizedBox(width: 150, height: 34,
                          child: CustomPaint(painter: _RewardButtonPainter(),
                              child: Row(mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.play_arrow_rounded,
                                        color: Color(0xFF07182D), size: 22),
                                    const SizedBox(width: 6),
                                    Text('WATCH AD', style: GoogleFonts.rajdhani(
                                        color: const Color(0xFF07182D), fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                                  ]))),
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
                  iconSize: 50,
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
                  iconSize: 50,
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
                  iconSize: 50,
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
    final index = widget.mode.index;
    final base = const [Color(0xFF183B60), Color(0xFF123B40), Color(0xFF40321C), Color(0xFF34264C)][index];
    final accent = const [Color(0xFF84BCE9), Color(0xFF62C9BC), Color(0xFFD3AE59), Color(0xFFC4A0E9)][index];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(offset: Offset(_shakeAnimation.value, 0), child: child),
        child: CustomPaint(
          painter: _HomeTilePainter(base, accent),
          child: Stack(children: [
            Positioned.fill(top: 8, bottom: 32, left: 7, right: 7,
              child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 126,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 54, height: 54, decoration: BoxDecoration(
                      shape: BoxShape.circle, color: accent.withValues(alpha: .08),
                      border: Border.all(color: accent.withValues(alpha: .65))),
                      child: Icon(Icons.gavel_rounded, size: 34, color: accent)),
                  const SizedBox(height: 7),
                  Text(index < 2 ? 'MINI AUCTION' : 'MEGA AUCTION', maxLines: 1,
                      style: GoogleFonts.cinzel(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                  Text(index.isEven ? 'LITE' : 'PRO', style: GoogleFonts.rajdhani(
                      color: accent, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 2)),
                  Divider(color: accent.withValues(alpha: .4), height: 5),
                  Text(index.isEven ? '5 PLAYERS' : '10 PLAYERS', style: GoogleFonts.robotoCondensed(
                      color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              )),
            ),
            if (widget.locked) Positioned(top: 7, right: 7, child: Icon(Icons.lock_outline, color: accent, size: 22)),
            Positioned(bottom: 1, left: 0, right: 0, child: Center(child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                showDialog(context: context, barrierDismissible: true,
                    barrierColor: Colors.black.withValues(alpha: .7),
                    builder: (context) => Dialog(backgroundColor: Colors.transparent,
                        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AuctionInfoDialog(mode: widget.mode)));
              },
              child: SizedBox(width: 48, height: 30, child: Icon(Icons.info_outline, color: accent, size: 24)),
            ))),
          ]),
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
          SizedBox(width: iconSize, height: iconSize, child: Icon(
              title == 'AD REWARDS' ? Icons.ondemand_video_outlined :
              title == 'SHOP' ? Icons.shopping_bag_outlined : Icons.settings_outlined,
              size: iconSize * .76, color: AppTheme.borderGold)),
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
          SizedBox(width: 50, height: 50, child: Icon(
              title == 'RULE BOOK' ? Icons.menu_book_outlined : Icons.logout,
              size: 38, color: AppTheme.borderGold)),

          const SizedBox(width: 5),
          Text(
            title,
            style: GoogleFonts.rajdhani(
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

class _HomeBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(24, 2)..lineTo(w-8, 2)..lineTo(w-24, h-2)..lineTo(8, h-2)..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF103D60));
    final p = Paint()..color = const Color(0xFFD9B76A)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawPath(path, p);
    canvas.drawLine(const Offset(15, 2), Offset(0, h-2), p..strokeWidth = 2);
    canvas.drawLine(Offset(w, 2), Offset(w-15, h-2), p);
  }
  @override
  bool shouldRepaint(covariant _HomeBannerPainter oldDelegate) => false;
}

class _HomeTilePainter extends CustomPainter {
  final Color base, accent;
  _HomeTilePainter(this.base, this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const c = 10.0;
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, Color.lerp(base, const Color(0xFF07182D), .45)!])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, p..strokeWidth = 2);
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.base != base || oldDelegate.accent != accent;
}


class _ProfileCoinPainter extends CustomPainter {
  const _ProfileCoinPainter();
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
  bool shouldRepaint(covariant _ProfileCoinPainter oldDelegate) => false;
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
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outer = Path()..moveTo(1,h/2)..lineTo(17,1)..lineTo(w-17,1)
      ..lineTo(w-1,h/2)..lineTo(w-17,h-1)..lineTo(17,h-1)..close();
    canvas.drawPath(outer, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF19466B), Color(0xFF061C38)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(outer, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final inner = Path()..moveTo(8,h/2)..lineTo(21,5)..lineTo(w-21,5)
      ..lineTo(w-8,h/2)..lineTo(w-21,h-5)..lineTo(21,h-5)..close();
    canvas.drawPath(inner, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 0.6);
    for (final x in [25.0,w-25]) {
      final y = h/2;
      canvas.drawPath(Path()..moveTo(x,y-4)..lineTo(x+4,y)..lineTo(x,y+4)
        ..lineTo(x-4,y)..close(), Paint()..color = AppTheme.borderGold);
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
