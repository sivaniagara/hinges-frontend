import 'package:flutter/material.dart';
import '../../domain/utils/rank_progression.dart';
import 'rank_celebration_dialog.dart';

/// Frontend-only max level presentation.
Future<void> showMaxLevelDialog(
  BuildContext context, {
  required int previousXp,
  required int currentXp,
}) {
  return showRankCelebration(
    context: context,
    kind: RankCelebrationKind.maxLevel,
    previous: RankProgression.snapshot(previousXp),
    current: RankProgression.snapshot(currentXp),
    reward: RankProgression.rewardsBetween(previousXp, currentXp),
  );
}
