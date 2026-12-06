
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
//import '../../../../core/utils/so_loud.dart';
import '../../../login/presentation/widgets/mandala_background.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';

class RuleBookScreen extends StatelessWidget {
  const RuleBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: MandalaBackground(
        animateContent: false,
        backGroundColor: AppTheme.deepNavy,

        // Background design opacity
        mandalaOpacity: 0.15,
        dotCircleOpacity: 0.15,

        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              // ================= HEADER =================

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
                          Image.asset(
                            AppImages.goldenStarLine,
                            width: 50,
                          ),

                          // Standard heading container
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
                              title: 'RULE BOOK',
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

                    // ================= HOME BUTTON =================

                    Positioned(
                      right: 5,
                      top: 5,
                      child: GestureDetector(
                        onTap: () {
                          context.pop();
                        },
                        child: Image.asset(
                          AppImages.homeMenuIcon,
                          width: 50,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ================= RULE BOOK TILES =================

              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 550,
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 2.6,
                      children: [
                        // MINI AUCTION LITE - BLUE

                        RuleCard(
                          title1: 'MINI AUCTION',
                          title2: 'LITE',
                          isLocked: false,
                          cardColor: const Color(0xff082F5D),
                          onTap: () {
                         //   playTap();
                            context.push(
                              '/ruleBook/miniAuctionLiteRuleBook',
                            );
                          },
                        ),

                        // MINI AUCTION PRO - GREEN

                        const RuleCard(
                          title1: 'MINI AUCTION',
                          title2: 'PRO',
                          isLocked: true,
                          cardColor: Color(0xff123D25),
                        ),

                        // MEGA AUCTION LITE - VIOLET

                        const RuleCard(
                          title1: 'MEGA AUCTION',
                          title2: 'LITE',
                          isLocked: true,
                          cardColor: Color(0xff361B59),
                        ),

                        // MEGA AUCTION PRO - RED

                        const RuleCard(
                          title1: 'MEGA AUCTION',
                          title2: 'PRO',
                          isLocked: true,
                          cardColor: Color(0xff591B1B),
                        ),
                      ],
                    ),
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

// ================= RULE CARD =================

class RuleCard extends StatefulWidget {
  final String title1;
  final String title2;
  final bool isLocked;
  final Color cardColor;
  final VoidCallback? onTap;

  const RuleCard({
    super.key,
    required this.title1,
    required this.title2,
    required this.isLocked,
    required this.cardColor,
    this.onTap,
  });

  @override
  State<RuleCard> createState() => _RuleCardState();
}

class _RuleCardState extends State<RuleCard>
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

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0, end: -12),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -12, end: 10),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 10, end: -8),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -8, end: 6),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 6, end: -3),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -3, end: 0),
        weight: 1,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isLocked) {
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

        // ================= CARD CONTAINER =================

        child: Container(
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppTheme.borderGold,
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          child: Row(
            children: [
              // ================= RULE BOOK ICON =================

              SizedBox(
                width: 70,
                height: 70,
                child: Image.asset(
                  AppImages.ruleBookMenuIcon,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(width: 10),

              // ================= CARD TEXT =================

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.title1} ${widget.title2}',
                      maxLines: 1,
                      softWrap: false,
                      style: GoogleFonts.rajdhani(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      'RULE BOOK',
                      style: GoogleFonts.rajdhani(
                        color: AppTheme.borderGold,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // ================= LOCK ICON =================

              if (widget.isLocked)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.lock,
                    color: AppTheme.borderGold,
                    size: 18,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
