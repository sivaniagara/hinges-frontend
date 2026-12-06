import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';
import '../../domain/entities/user_data_entity.dart';

class ShopScreen extends StatelessWidget {
  final UserDataEntity userData;
  const ShopScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
  //  final size = MediaQuery.of(context).size;
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        color: AppTheme.deepNavy,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [

// C STYLE - TRANSPARENT IBL BACKGROUND
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.06,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const double logoSize = 55;
                        const double horizontalSpacing = 110;
                        const double verticalSpacing = 90;

                        final int columns =
                            (constraints.maxWidth / horizontalSpacing).ceil() + 1;

                        final int rows =
                            (constraints.maxHeight / verticalSpacing).ceil() + 1;

                        return Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            for (int row = 0; row < rows; row++)
                              for (int col = 0; col < columns; col++)
                                Positioned(
                                  left: col * horizontalSpacing +
                                      (row.isOdd ? horizontalSpacing / 2 : 0),
                                  top: row * verticalSpacing,
                                  child: Image.asset(
                                    AppImages.indianBiddingLeague,
                                    width: logoSize,
                                    height: logoSize,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: Stack(
                      children: [
                        Center(
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(AppImages.goldenStarLine, width: 50),
                              Container(
                                width: 200,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xff082F5D),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppTheme.borderGold,
                                    width: 1.5,
                                  ),
                                ),
                                child: const GoldenTitle(
                                  title: 'SHOP',
                                  fontSize: 20,
                                ),
                              ),
                              Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(math.pi),
                                child: Image.asset(
                                  AppImages.goldenStarLine,
                                  width: 50,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 5,
                          top: 5,
                          child: GestureDetector(
                            onTap: () => context.pop(),
                            child: Image.asset(
                              AppImages.homeMenuIcon,
                              width: 50, // A Size
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 10,
                                children: [
                                  Container(
                                    width: 200,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: AssetImage(
                                          AppImages.titleGoldenFrame,
                                        ),
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    child: Text(
                                      'BUY COINS',
                                      style: GoogleFonts.rajdhani(
                                        color: AppTheme.borderGold,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ),
                                  ShopItemCard(
                                    price: '10',
                                    coins: '500',
                                    image: AppImages.coinsIcon,
                                    locked: true,
                                  ),
                                  ShopItemCard(
                                    price: '50',
                                    coins: '2,500',
                                    image: AppImages.coinsIcon,
                                    locked: true,
                                  ),
                                  ShopItemCard(
                                    price: '99',
                                    coins: '10,000',
                                    image: AppImages.coinsIcon,
                                    locked: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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

class ShopItemCard extends StatefulWidget {
  final String price;
  final String coins;
  final String image;
  final bool locked;
  final VoidCallback? onTap;

  const ShopItemCard({
    super.key,
    required this.price,
    required this.coins,
    required this.image,
    this.locked = false,
    this.onTap,
  });

  @override
  State<ShopItemCard> createState() => _ShopItemCardState();
}

class _ShopItemCardState extends State<ShopItemCard>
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
        TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -10, end: 8), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -6, end: 4), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 4, end: -2), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -2, end: 0), weight: 1),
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
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0);
      return;
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: child,
          );
        },
        child: Container(
          height: 55,
          width: 400,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppImages.goldenChamberFrame),
              fit: BoxFit.fill,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(widget.image, width: 40, height: 45),
              SizedBox(
                width: 100,
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Rs. ',
                          style: GoogleFonts.rajdhani(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.price,
                          style: GoogleFonts.rajdhani(
                            color: AppTheme.borderGold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Image.asset(
                      AppImages.highlightValue,
                      width: 80,
                      height: 10,
                      fit: BoxFit.fitHeight,
                    ),
                  ],
                ),
              ),
              Transform.rotate(
                angle: 90 * 3.1415926535 / 180,
                child: Image.asset(AppImages.highlightValue, width: 60),
              ),

              /// Coins Section
              SizedBox(
                width: 100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.coins,
                      style: GoogleFonts.rajdhani(
                        color: AppTheme.borderGold,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'COINS',
                      style: GoogleFonts.rajdhani(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.locked)
                Icon(Icons.lock, color: AppTheme.borderGold, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

