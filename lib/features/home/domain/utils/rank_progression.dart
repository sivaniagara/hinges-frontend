// Pure frontend definitions/calculations. No network, wallet or persistence.
// The future backend must be authoritative for XP and reward claims.

enum ProgressionAuctionMode { miniLite, miniPro, megaLite, megaPro }
enum ProgressionArena { classic, premium, elite, royal }

class RankTier {
  final int index;
  final String name;
  final int firstLevel;
  final int lastLevel;
  final int unlockXp;
  final int levelReward;
  final int rankReward;

  const RankTier(this.index, this.name, this.firstLevel, this.lastLevel,
      this.unlockXp, this.levelReward, this.rankReward);
}

class ProgressionSnapshot {
  final int totalXp;
  final int level;
  final RankTier rank;
  final int xpIntoLevel;
  final int xpForNextLevel;

  const ProgressionSnapshot._({
    required this.totalXp,
    required this.level,
    required this.rank,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  bool get isMaxLevel => level == RankProgression.maxLevel;
  double get fraction => isMaxLevel ? 1.0 : xpIntoLevel / xpForNextLevel;
  int? get nextLevel => isMaxLevel ? null : level + 1;
}

class ProgressionReward {
  final int levelCoins;
  final int rankCoins;
  final int milestoneCoins;
  const ProgressionReward({
    required this.levelCoins,
    required this.rankCoins,
    required this.milestoneCoins,
  });
  int get totalCoins => levelCoins + rankCoins + milestoneCoins;
}

class RankProgression {
  RankProgression._();

  static const int maxLevel = 100;
  static const int maxXp = 106920;
  static const int level100Bonus = 3650;

  // RN4 and LR1 (the proposed 25-coin correction was cancelled).
  static const List<RankTier> ranks = [
    RankTier(0, 'Auction Debutant', 1, 10, 0, 10, 0),
    RankTier(1, 'Rising Bidder', 11, 20, 1900, 15, 100),
    RankTier(2, 'Talent Scout', 21, 30, 5800, 20, 150),
    RankTier(3, 'Squad Builder', 31, 40, 11700, 25, 200),
    RankTier(4, 'Bid Strategist', 41, 50, 19600, 30, 250),
    RankTier(5, 'Franchise Architect', 51, 60, 29500, 35, 350),
    RankTier(6, 'Auction Veteran', 61, 70, 41400, 40, 500),
    RankTier(7, 'Auction Master', 71, 80, 55300, 50, 750),
    RankTier(8, 'League Champion', 81, 90, 71200, 75, 1000),
    RankTier(9, 'IBL Legend', 91, 100, 89100, 100, 1500),
  ];

  // LP2: cumulative lifetime XP and +20 per subsequent level.
  static int xpRequiredForLevel(int level) {
    if (level < 1 || level > maxLevel) {
      throw RangeError.range(level, 1, maxLevel, 'level');
    }
    return (level - 1) * (10 * level + 80);
  }

  static int xpToReachLevel(int level) {
    if (level < 1 || level > maxLevel) {
      throw RangeError.range(level, 1, maxLevel, 'level');
    }
    return level == 1
        ? 0
        : xpRequiredForLevel(level) - xpRequiredForLevel(level - 1);
  }

  static RankTier rankForLevel(int level) {
    if (level < 1 || level > maxLevel) {
      throw RangeError.range(level, 1, maxLevel, 'level');
    }
    return ranks[(level - 1) ~/ 10];
  }

  static ProgressionSnapshot snapshot(int totalXp) {
    final xp = totalXp.clamp(0, maxXp).toInt();
    var level = 1;
    // Only 100 thresholds; no timer or background work.
    while (level < maxLevel && xp >= xpRequiredForLevel(level + 1)) {
      level++;
    }
    return ProgressionSnapshot._(
      totalXp: xp,
      level: level,
      rank: rankForLevel(level),
      xpIntoLevel: xp - xpRequiredForLevel(level),
      xpForNextLevel: level == maxLevel ? 0 : xpToReachLevel(level + 1),
    );
  }

  /// Pure calculation of rewards for thresholds crossed, not a credit/claim.
  /// Persisting the previous authoritative XP and claims is the backend's job.
  static ProgressionReward rewardsBetween(int previousXp, int newXp) {
    final previousLevel = snapshot(previousXp).level;
    final currentLevel = snapshot(newXp).level;
    var levelCoins = 0;
    var rankCoins = 0;
    var milestoneCoins = 0;
    for (var level = previousLevel + 1; level <= currentLevel; level++) {
      final rank = rankForLevel(level);
      levelCoins += rank.levelReward;
      if (level == rank.firstLevel) rankCoins += rank.rankReward;
      if (level == maxLevel) milestoneCoins += level100Bonus;
    }
    return ProgressionReward(
      levelCoins: levelCoins,
      rankCoins: rankCoins,
      milestoneCoins: milestoneCoins,
    );
  }

  // XP1. Rows follow ProgressionAuctionMode order.
  static const List<List<int>> positionXp = [
    [100, 75, 60, 45, 30],
    [200, 150, 120, 100, 85, 70, 60, 50, 40, 30],
    [250, 190, 150, 110, 75],
    [350, 270, 220, 180, 150, 120, 100, 80, 70, 60],
  ];
  static const List<int> qualificationXp = [20, 30, 40, 50];
  static const List<int> threeWinXp = [30, 45, 60, 75];
  static const List<int> fiveWinXp = [50, 75, 100, 125];
  static const List<double> arenaMultiplier = [1, 1.15, 1.30, 1.50];

  /// Preview-only estimate. Streak bonuses are awarded on exact milestone
  /// wins (3 or 5), not for every subsequent win; daily bonus once per day
  /// must eventually be enforced by the server.
  static int estimateAuctionXp({
    required ProgressionAuctionMode mode,
    required int position,
    ProgressionArena arena = ProgressionArena.classic,
    required bool qualified,
    bool completed = true,
    bool serverCancelled = false,
    bool playWithFriends = false,
    bool firstAuctionOfDay = false,
    int consecutiveWins = 0,
  }) {
    if (!completed || serverCancelled) return 0;
    final row = positionXp[mode.index];
    if (position < 1 || position > row.length) {
      throw RangeError.range(position, 1, row.length, 'position');
    }
    double xp = row[position - 1].toDouble();
    if (!qualified) {
      xp *= .25;
    } else {
      xp += qualificationXp[mode.index];
      if (firstAuctionOfDay) xp += 10;
      if (position == 1 && consecutiveWins == 3) {
        xp += threeWinXp[mode.index];
      }
      if (position == 1 && consecutiveWins == 5) {
        xp += fiveWinXp[mode.index];
      }
    }
    xp *= arenaMultiplier[arena.index];
    if (playWithFriends) xp *= .50;
    return xp.round();
  }

  static String formatXp(int number) {
    final digits = number.toString();
    return digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }
}
