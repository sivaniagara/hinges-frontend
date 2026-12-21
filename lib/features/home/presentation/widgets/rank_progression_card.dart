import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/utils/rank_progression.dart';
import 'profile_ui.dart';
import 'rank_badge.dart';

/// PS2: current level and rank title are in User Info beside the user icon.
/// This panel shows the same BD1 badge and the XP progress details only.
class RankProgressionCard extends StatelessWidget {
  final ProgressionSnapshot progression;
  final VoidCallback onViewRanks;
  const RankProgressionCard({
    super.key,
    required this.progression,
    required this.onViewRanks,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          RankBadge(rank: progression.rank, size: 82),
          const SizedBox(width: 8),
          const SizedBox(
            width: 1,
            height: 92,
            child: ColoredBox(color: AppTheme.borderGold),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('RANK INFO', style: profileHeading(size: 15)),
                const SizedBox(height: 8),
                Semantics(
                  label: 'XP progress',
                  value: '${(progression.fraction * 100).round()} percent',
                  child: Container(
                    height: 9,
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: const Color(0xFF183B60),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: AppTheme.borderGold, width: .8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progression.fraction,
                          heightFactor: 1,
                          child: const ColoredBox(color: AppTheme.borderGold),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      progression.isMaxLevel
                          ? 'MAX LEVEL REACHED'
                          : '${RankProgression.formatXp(progression.xpIntoLevel)} / '
                            '${RankProgression.formatXp(progression.xpForNextLevel)} XP',
                      style: profileBody(size: 11),
                    ),
                    if (!progression.isMaxLevel)
                      Text('NEXT LEVEL ${progression.nextLevel}',
                          style: profileBody(size: 11)),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'TOTAL XP  ',
                        style: profileBody(size: 12),
                        children: [
                          TextSpan(
                            text: RankProgression.formatXp(progression.totalXp),
                            style: profileBody(
                              color: AppTheme.borderGold,
                              size: 15,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ProfileActionButton(
                      label: 'VIEW RANKS',
                      onPressed: onViewRanks,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
}
