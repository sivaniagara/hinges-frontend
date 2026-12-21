import 'package:flutter/material.dart';
import '../../../../core/presentation/widgets/w_header.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../domain/utils/rank_progression.dart';
import 'profile_ui.dart';
import 'rank_badge.dart';

enum RankCelebrationKind { levelUp, rankUp, maxLevel }

/// Shared lightweight presentation only. No XP or wallet updates.
class RankCelebrationDialog extends StatefulWidget {
  final RankCelebrationKind kind;
  final ProgressionSnapshot previous;
  final ProgressionSnapshot current;
  final ProgressionReward reward;
  final bool preview;

  const RankCelebrationDialog({
    super.key,
    required this.kind,
    required this.previous,
    required this.current,
    required this.reward,
    this.preview = true,
  });

  @override
  State<RankCelebrationDialog> createState() => _RankCelebrationDialogState();
}

class _RankCelebrationDialogState extends State<RankCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  bool _collecting = false;

  Duration get _duration => switch (widget.kind) {
        RankCelebrationKind.levelUp => const Duration(seconds: 2),
        RankCelebrationKind.rankUp => const Duration(seconds: 3),
        RankCelebrationKind.maxLevel => const Duration(seconds: 5),
      };

  String get _title => switch (widget.kind) {
        RankCelebrationKind.levelUp => 'LEVEL UP',
        RankCelebrationKind.rankUp => 'RANK UP',
        RankCelebrationKind.maxLevel => 'MAX LEVEL REACHED',
      };

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: _duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_collecting) return;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final route = ModalRoute.of(context);
    playCommonButtonFeedback(CommonButtonFeedback.confirmation);
    setState(() => _collecting = true);
    if (widget.reward.totalCoins > 0) playRewardCollectionAudio();
    if (!reducedMotion) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    // Outside tap/back may have dismissed this very dialog during the delay.
    if (!mounted || route?.isCurrent != true) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final viewport = MediaQuery.sizeOf(context);
    final wide = viewport.width >= viewport.height;
    final designWidth = wide ? 465.0 : 320.0;
    final badges = AnimatedBuilder(
      animation: _entrance,
      child: _CelebrationSymbols(
        kind: widget.kind,
        previous: widget.previous,
        current: widget.current,
      ),
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(
          (_entrance.value * 2.5).clamp(0.0, 1.0).toDouble(),
        );
        return Opacity(
          opacity: .65 + .35 * t,
          child: Transform.scale(scale: .94 + .06 * t, child: child),
        );
      },
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.current.rank.name.toUpperCase(),
            textAlign: TextAlign.center, style: profileHeading(size: 16)),
        const SizedBox(height: 3),
        Text(
          widget.kind == RankCelebrationKind.levelUp
              ? 'LEVEL ${widget.previous.level} → ${widget.current.level}'
              : 'LEVEL ${widget.current.level}',
          textAlign: TextAlign.center,
          style: profileBody(
            size: 19, color: AppTheme.borderGold, weight: FontWeight.w800,
          ),
        ),
        const ProfileDivider(),
        AnimatedOpacity(
          duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 200),
          opacity: _collecting ? .4 : 1,
          child: AnimatedScale(
            duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 200),
            scale: _collecting ? .85 : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ProfileCoinIcon(size: 22),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    '${RankProgression.formatXp(widget.reward.totalCoins)} IBL COINS',
                    textAlign: TextAlign.center,
                    style: profileHeading(size: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.preview) ...[
          const SizedBox(height: 3),
          Text('No coins will be credited.',
              textAlign: TextAlign.center,
              style: profileBody(size: 11, color: Colors.white70)),
        ],
      ],
    );
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ProfilePanel(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: ProfileFitBox(
          width: designWidth - 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WHeader(title: _title, width: 288),
              if (widget.preview) ...[
                const SizedBox(height: 4),
                Text('PREVIEW ONLY',
                    textAlign: TextAlign.center,
                    style: profileBody(size: 10, color: Colors.white70)),
              ],
              const SizedBox(height: 6),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 44, child: badges),
                    const SizedBox(width: 10),
                    Expanded(flex: 56, child: details),
                  ],
                )
              else ...[
                badges,
                const SizedBox(height: 6),
                details,
              ],
              const SizedBox(height: 4),
              // The action is inside the fitted content, never below its edge.
              Center(
                child: _collecting
                    ? const SizedBox(height: 44)
                    : ProfileActionButton(label: 'CONTINUE', onPressed: _continue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CelebrationSymbols extends StatelessWidget {
  final RankCelebrationKind kind;
  final ProgressionSnapshot previous;
  final ProgressionSnapshot current;
  const _CelebrationSymbols({
    required this.kind,
    required this.previous,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    if (kind == RankCelebrationKind.rankUp) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RankBadge(rank: previous.rank, size: 63),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.arrow_forward_rounded,
                color: AppTheme.borderGold, size: 20),
          ),
          RankBadge(rank: current.rank, size: 78),
        ],
      );
    }
    return Center(
      child: RankBadge(
        rank: current.rank,
        size: kind == RankCelebrationKind.maxLevel ? 112 : 96,
      ),
    );
  }
}

Future<void> showRankCelebration({
  required BuildContext context,
  required RankCelebrationKind kind,
  required ProgressionSnapshot previous,
  required ProgressionSnapshot current,
  required ProgressionReward reward,
  bool preview = true,
}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .8),
      builder: (_) => RankCelebrationDialog(
        kind: kind,
        previous: previous,
        current: current,
        reward: reward,
        preview: preview,
      ),
    );
