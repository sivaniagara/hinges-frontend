import 'package:flutter_test/flutter_test.dart';
import 'package:hinges_frontend/features/home/domain/utils/rank_progression.dart';

void main() {
  test('LP2: every level boundary and rank unlock is consistent', () {
    for (var level = 1; level <= 100; level++) {
      final xp = RankProgression.xpRequiredForLevel(level);
      final snapshot = RankProgression.snapshot(xp);
      expect(snapshot.level, level);
      expect(snapshot.rank.index, (level - 1) ~/ 10);
      if (level > 1) {
        expect(RankProgression.snapshot(xp - 1).level, level - 1);
        expect(RankProgression.xpToReachLevel(level), 100 + 20 * (level - 2));
      }
    }
    for (final rank in RankProgression.ranks) {
      expect(rank.unlockXp, RankProgression.xpRequiredForLevel(rank.firstLevel));
    }
    expect(RankProgression.snapshot(-100).level, 1);
    final max = RankProgression.snapshot(999999);
    expect(max.level, 100);
    expect(max.totalXp, 106920);
    expect(max.fraction, 1);
    expect(max.nextLevel, isNull);
  });

  test('LP2: approved profile preview demonstrates level 24', () {
    final snapshot = RankProgression.snapshot(7500);
    expect(snapshot.level, 24);
    expect(snapshot.rank.name, 'Talent Scout');
    expect(snapshot.xpIntoLevel, 140);
    expect(snapshot.xpForNextLevel, 560);
    expect(snapshot.fraction, .25);
  });

  test('LR1: unchanged complete rewards and celebration examples', () {
    final total = RankProgression.rewardsBetween(0, 106920);
    expect(total.levelCoins, 3990);
    expect(total.rankCoins, 4800);
    expect(total.milestoneCoins, 3650);
    expect(total.totalCoins, 12440);
    expect(RankProgression.rewardsBetween(3220, 3600).totalCoins, 15);
    expect(RankProgression.rewardsBetween(5320, 5800).totalCoins, 170);
    expect(RankProgression.rewardsBetween(104860, 106920).totalCoins, 3750);
    expect(RankProgression.rewardsBetween(1900, 1900).totalCoins, 0);
    expect(RankProgression.rewardsBetween(1900, 0).totalCoins, 0);
  });

  test('XP1: winners, losses, unqualified and unavailable auctions', () {
    for (final mode in ProgressionAuctionMode.values) {
      final row = RankProgression.positionXp[mode.index];
      for (var position = 1; position <= row.length; position++) {
        final result = RankProgression.estimateAuctionXp(
          mode: mode, position: position, qualified: true,
        );
        expect(result, row[position - 1] + RankProgression.qualificationXp[mode.index]);
      }
    }
    expect(RankProgression.estimateAuctionXp(
      mode: ProgressionAuctionMode.miniLite, position: 1, qualified: false,
    ), 25);
    expect(RankProgression.estimateAuctionXp(
      mode: ProgressionAuctionMode.megaPro, position: 1, qualified: true,
      arena: ProgressionArena.royal, firstAuctionOfDay: true,
      consecutiveWins: 3, playWithFriends: true,
    ), 364);
    expect(RankProgression.estimateAuctionXp(
      mode: ProgressionAuctionMode.miniLite, position: 1,
      qualified: true, completed: false,
    ), 0);
    expect(RankProgression.estimateAuctionXp(
      mode: ProgressionAuctionMode.miniLite, position: 1,
      qualified: true, serverCancelled: true,
    ), 0);
    expect(() => RankProgression.estimateAuctionXp(
      mode: ProgressionAuctionMode.miniLite, position: 6, qualified: true,
    ), throwsRangeError);
  });
}
