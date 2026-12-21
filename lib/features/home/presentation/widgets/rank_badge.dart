import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../domain/utils/rank_progression.dart';

class RankBadge extends StatelessWidget {
  final RankTier rank;
  final double size;
  final bool locked;

  const RankBadge({
    super.key,
    required this.rank,
    this.size = 88,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${rank.name} badge${locked ? ', locked' : ''}',
        image: true,
        child: SizedBox.square(
          dimension: size,
          child: Opacity(
            opacity: locked ? .46 : 1,
            child: Image.asset(
              AppImages.rankBadges[rank.index],
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const Icon(
                Icons.shield_outlined,
                color: AppTheme.borderGold,
              ),
            ),
          ),
        ),
      );
}
