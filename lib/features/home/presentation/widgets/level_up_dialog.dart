import 'package:flutter/material.dart';
import '../../domain/utils/rank_progression.dart';
import 'rank_celebration_dialog.dart';

/// Frontend-only level up presentation.
Future<void> showLevelUpDialog(
  BuildContext context, {
  required int previousXp,
  required int currentXp,
}) {
  return showRankCelebration(
    context: context,
    kind: RankCelebrationKind.levelUp,
    previous: RankProgression.snapshot(previousXp),
    current: RankProgression.snapshot(currentXp),
    reward: RankProgression.rewardsBetween(previousXp, currentXp),
  );
}
