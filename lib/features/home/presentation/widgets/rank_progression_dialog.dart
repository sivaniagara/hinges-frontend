import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../domain/utils/rank_progression.dart';
import 'profile_ui.dart';
import 'rank_badge.dart';

Future<void> showRankProgressionDialog(
  BuildContext context,
  ProgressionSnapshot progression,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: .8),
    builder: (_) => RankProgressionDialog(progression: progression),
  );
}

class RankProgressionDialog extends StatelessWidget {
  final ProgressionSnapshot progression;
  const RankProgressionDialog({super.key, required this.progression});

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final wide = viewport.width >= viewport.height;
    // RP1: 5×2 in landscape; 2×5 in portrait to keep names legible.
    final columns = wide ? 5 : 2;
    final rows = RankProgression.ranks.length ~/ columns;
    final designWidth = wide
        ? (viewport.width - 24).clamp(580.0, 780.0).toDouble()
        : (viewport.width - 24).clamp(300.0, 410.0).toDouble();
    final badgeSize = wide ? 54.0 : 55.0;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: ProfilePanel(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
        child: ProfileFitBox(
          width: designWidth - 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileHeaderRow(
                title: 'RANK PROGRESSION',
                trailing: ProfileIconButton(
                  icon: Icons.close_rounded,
                  iconSize: 28,
                  tooltip: 'Close ranks',
                  onPressed: () {
                    playCommonButtonFeedback(CommonButtonFeedback.navigation);
                    Navigator.of(context).pop();
                  },
                ),
              ),
              const ProfileDivider(),
              for (var row = 0; row < rows; row++) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < columns; col++)
                        Expanded(
                          child: _RankCell(
                            rank: RankProgression.ranks[row * columns + col],
                            progression: progression,
                            badgeSize: badgeSize,
                          ),
                        ),
                    ],
                  ),
                ),
                if (row < rows - 1)
                  const Divider(
                    height: 5,
                    thickness: .5,
                    color: AppTheme.borderGold,
                  ),
              ],
              const ProfileDivider(),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 3,
                children: [
                  Text('CURRENT LEVEL ${progression.level}',
                      style: profileBody(size: 13)),
                  Text('TOTAL XP ${RankProgression.formatXp(progression.totalXp)}',
                      style: profileBody(size: 13, color: AppTheme.borderGold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankCell extends StatelessWidget {
  final RankTier rank;
  final ProgressionSnapshot progression;
  final double badgeSize;

  const _RankCell({
    required this.rank,
    required this.progression,
    required this.badgeSize,
  });

  @override
  Widget build(BuildContext context) {
    final current = rank.index == progression.rank.index;
    final completed = rank.index < progression.rank.index;
    final locked = rank.index > progression.rank.index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            width: .9,
            color: current ? AppTheme.borderGold : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RankBadge(rank: rank, locked: locked, size: badgeSize),
            SizedBox(
              height: 14,
              width: double.infinity,
              child: current
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('CURRENT',
                          style: profileBody(
                              size: 10, color: AppTheme.borderGold,
                              weight: FontWeight.w800)),
                    )
                  : Icon(
                      completed ? Icons.check_circle : Icons.lock_outline,
                      size: 13,
                      color: completed
                          ? const Color(0xFF62C9BC)
                          : AppTheme.borderGold,
                    ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 25,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _label(rank.name),
                  textAlign: TextAlign.center,
                  style: profileBody(size: 12, weight: FontWeight.w700),
                ),
              ),
            ),
            Text('LV ${rank.firstLevel}–${rank.lastLevel}',
                textAlign: TextAlign.center, style: profileBody(size: 10)),
            Text('${RankProgression.formatXp(rank.unlockXp)} XP',
                textAlign: TextAlign.center,
                style: profileBody(size: 11, color: AppTheme.borderGold)),
          ],
        ),
      ),
    );
  }

  // All approved RN4 names have two words. Keep the labels evenly aligned.
  String _label(String name) => name.toUpperCase().replaceFirst(' ', '\n');
}
