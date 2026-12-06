import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/features/login/presentation/widgets/mandala_background.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';

/// Rule book detail screen for "Mini Auction Lite".
///
/// Design language: real glassmorphism (frosted blur panels, not flat black
/// overlays) so the cards sit on top of the blue starfield background rather
/// than fighting it. Each category carries its own accent color — pulled
/// from the same curated gradients — so tabs and their content read as
/// distinct sections while staying inside one cohesive gold/blue palette.
class MiniAuctionLiteRuleBookScreen extends StatefulWidget {
  const MiniAuctionLiteRuleBookScreen({super.key});

  @override
  State<MiniAuctionLiteRuleBookScreen> createState() => _RuleBookScreenState();
}

class _RuleBookScreenState extends State<MiniAuctionLiteRuleBookScreen> {
  static final List<_RuleCategory> _categories = [
    _RuleCategory(
      label: 'OVERVIEW',
      accent: const Color(0xFFFDC830),
      sections: [
        _RuleSection(
          number: '1',
          title: 'Match Format',
          icon: Icons.people_outline,
          paragraphs: [
            'Mini Auction Lite is a multiplayer cricket auction where 5 users compete simultaneously. Each auction room consists of 5 participants, with every player representing one randomly allocated franchise.',
          ],
        ),
        _RuleSection(
          number: '2',
          title: 'Franchise Allocation',
          icon: Icons.business_center_outlined,
          paragraphs: [
            'A total of 10 franchises are available in the game. At the beginning of each auction, 5 franchises are randomly assigned to the participating users. Each user represents only the franchise allocated to them for that auction.',
          ],
        ),
      ],
    ),
    _RuleCategory(
      label: 'SQUAD & BOWLING',
      accent: const Color(0xFF4FC3F7),
      sections: [
        _RuleSection(
          number: '3',
          title: 'Squad Status',
          icon: Icons.sports_cricket_outlined,
          paragraphs: [
            'Every franchise begins the auction with a partially completed squad — 12 total player slots, 7 already filled, 5 to be filled during the auction.',
          ],
          statTiles: const [
            _StatTile('SQUAD RATING', '59.5'),
            _StatTile('TOTAL PURSE', '₹60.00 Cr'),
            _StatTile('PURSE SPENT', '₹35.00 Cr'),
            _StatTile('PURSE LEFT', '₹25.00 Cr', highlight: true),
          ],
          footnote: 'The objective is to complete the remaining five player slots while maintaining all squad requirements.',
        ),
        _RuleSection(
          number: '4',
          title: 'Squad Composition Rules',
          icon: Icons.assignment_turned_in_outlined,
          paragraphs: ['To successfully complete the squad, users must fill the remaining five vacancies as follows:'],
          table: const _RuleTable(
            headers: ['Role', 'Total', 'Filled', 'Auction'],
            rows: [
              ['Batsman', '3', '2', '1'],
              ['Wicket-Keeper', '2', '1', '1'],
              ['All-Rounder', '4', '2', '2'],
              ['Bowler', '3', '2', '1'],
            ],
            highlightLastColumn: true,
          ),
          footnote: 'Every completed squad must satisfy the above composition.',
        ),
        _RuleSection(
          number: '5',
          title: 'Category Requirements',
          icon: Icons.category_outlined,
          paragraphs: ['The completed squad must also satisfy the player category distribution. Remaining players required:'],
          table: const _RuleTable(
            headers: ['Category', 'Total', 'Filled', 'Auction'],
            rows: [
              ['Indian Capped (ICP)', '5', '3', '2'],
              ['Foreign Player (FP)', '4', '2', '2'],
              ['Indian Uncapped (IUP)', '3', '2', '1'],
            ],
            highlightLastColumn: true,
          ),
          footnote: 'Failure to satisfy the category requirements will result in squad disqualification.',
          emphasizeFootnote: true,
        ),
        _RuleSection(
          number: '6',
          title: 'Bowling Combination',
          icon: Icons.sports_baseball_outlined,
          paragraphs: [
            'Every completed squad must contain a balanced bowling attack. Across the combined All-Rounder and Bowler positions (7 players), the squad must include:',
          ],
          bullets: const [
            'One Right Arm Fast (RAF)',
            'One Left Arm Fast (LAF)',
            'One Right Arm Spin (RAS)',
            'One Left Arm Spin (LAS)',
          ],
          footnote: 'Out of the above four bowling variation slots, any two may already be filled in the pre-filled squad. Users complete only the remaining two during the auction.',
        ),
        _RuleSection(
          number: '7',
          title: 'Auction Structure',
          icon: Icons.timeline_outlined,
          paragraphs: [
            'The auction consists of 5 rounds. Rounds 1–4 consist of role-based player sets, randomized for every auction room:',
          ],
          bullets: const ['Batsmen Set', 'Wicket-Keepers Set', 'All-Rounders Set', 'Bowlers Set'],
          footnote: 'Round 5 is always the Accelerated Set and is fixed as the final round. A Round Break (30 Seconds) is provided after each round to review squads and plan strategy.',
        ),
        _RuleSection(
          number: '8',
          title: 'Player Information',
          icon: Icons.assignment_outlined,
          paragraphs: ['Every player presented during the auction includes:'],
          bullets: const [
            'Player Name',
            'Base Price',
            'Player Rating',
            'Player Category',
            'Playing Role',
            'Country',
            'Player Description',
          ],
          footnote: 'Users are expected to carefully analyse the player information and formulate their bidding strategy accordingly.',
        ),
      ],
    ),
    _RuleCategory(
      label: 'BIDDING & QUALIFICATION',
      accent: const Color(0xFFFFA451),
      sections: [
        _RuleSection(
          number: '9',
          title: 'Bidding Rules',
          icon: Icons.attach_money_outlined,
          paragraphs: ['Each successful bid increases the player\'s price by ₹0.25 Crore (25 Lakhs). Users:'],
          bullets: const [
            'Cannot bid beyond their remaining purse.',
            'Cannot purchase players for already completed squad slots.',
            'Must maintain sufficient purse throughout the auction.',
            'Must ensure every purchase contributes towards mandatory squad requirements.',
          ],
          footnote: 'Any invalid bid shall not be accepted by the Auctioneer.',
        ),
        _RuleSection(
          number: '10',
          title: 'Qualification & Eligibility',
          icon: Icons.verified_outlined,
          paragraphs: [
            'The "My Squad" section displays completed slots in Green and incomplete slots in Red. To qualify for the final rankings, users must satisfy all of the following before the auction concludes:',
          ],
          bullets: const [
            'Every incomplete (Red) slot must be successfully filled and turned Green.',
            'Every mandatory squad composition requirement must be satisfied.',
            'Every mandatory player category requirement must be satisfied.',
            'Every mandatory bowling combination requirement must be satisfied.',
            'The squad must be completed within the available purse and auction rules.',
          ],
          footnote: 'Only Qualified users shall be eligible to appear in the final rankings and compete for prize rewards.',
          emphasizeFootnote: true,
        ),
        _RuleSection(
          number: '11',
          title: 'Accelerated Set',
          icon: Icons.speed_outlined,
          paragraphs: [
            'The fifth and final round is known as the Accelerated Set — the final opportunity to complete any remaining squad requirements before the auction concludes.',
            'Users are encouraged to strategically manage their purse during earlier rounds so they can effectively utilize the Accelerated Set if required.',
          ],
        ),
        _RuleSection(
          number: '12',
          title: 'Disqualification',
          icon: Icons.warning_amber_outlined,
          paragraphs: ['A user shall be Disqualified if:'],
          bullets: const [
            'One or more required squad slots remain incomplete.',
            'Any mandatory role requirement is not satisfied.',
            'Any mandatory player category requirement is not fulfilled.',
            'The mandatory bowling combination requirements are not met.',
            'The squad violates any auction rule or eligibility requirement.',
          ],
          footnote: 'Disqualified users shall not be considered for rankings or prize rewards.',
          emphasizeFootnote: true,
        ),
      ],
    ),
    _RuleCategory(
      label: 'RESULTS & PRIZES',
      accent: const Color(0xFFE85D9E),
      sections: [
        _RuleSection(
          number: '13',
          title: 'Prize Eligibility',
          icon: Icons.redeem_outlined,
          paragraphs: [
            'Only users who successfully qualify before the completion of the auction shall be eligible for prize rewards. Disqualified users shall not receive any prize rewards irrespective of:',
          ],
          bullets: const ['Final Squad Rating', 'Remaining Purse', 'Number of Players Purchased', 'Individual Player Ratings'],
        ),
        _RuleSection(
          number: '14',
          title: 'Points Table',
          icon: Icons.leaderboard_outlined,
          paragraphs: ['The Points Table displays live standings of all participating users and their franchises throughout the auction, determined based on:'],
          bullets: const ['Total Squad Rating', 'Remaining Purse'],
          footnote: 'The Points Table updates in real time as users purchase players. Monitor it regularly to adjust your bidding strategy.',
        ),
        _RuleSection(
          number: '15',
          title: 'Result',
          icon: Icons.military_tech_outlined,
          paragraphs: ['Once the auction concludes, only Qualified users are considered for final rankings, determined using the following order of priority:'],
          bullets: const [
            'Primary Criteria — ranked by Final Squad Rating. Top 3 receive Gold, Silver, Bronze.',
            'Tie-Breaker 1 — if Final Squad Rating ties, higher Remaining Purse ranks higher.',
            'Tie-Breaker 2 — if both tie, the highest-rated Indian Capped Player (ICP) ranks higher.',
          ],
          footnote: 'Build squads with higher-rated players while managing your purse efficiently throughout the auction.',
        ),
        _RuleSection(
          number: '16',
          title: "Auctioneer's Decision",
          icon: Icons.gavel_rounded,
          paragraphs: [
            "The Auctioneer's decisions regarding auction proceedings, bid acceptance, player allocation, rule interpretation, technical validations, qualification, final rankings, and result declaration shall be final and binding on all participating users.",
          ],
        ),
        _RuleSection(
          number: '17',
          title: 'Abbreviations',
          icon: Icons.book_outlined,
          table: const _RuleTable(
            headers: ['Abbr.', 'Meaning'],
            rows: [
              ['ICP', 'Indian Capped Player'],
              ['FP', 'Foreign Player'],
              ['IUP', 'Indian Uncapped Player'],
              ['BAT', 'Batsman'],
              ['WK', 'Wicket-Keeper'],
              ['ALR', 'All-Rounder'],
              ['BOWL', 'Bowler'],
              ['CAT.', 'Category'],
              ['FR.', 'Franchise'],
              ['CTRY.', 'Country'],
              ['PR.', 'Purse Remaining'],
              ['RHB', 'Right-Handed Batsman'],
              ['LHB', 'Left-Handed Batsman'],
              ['RAF', 'Right Arm Fast'],
              ['LAF', 'Left Arm Fast'],
              ['RAS', 'Right Arm Spin'],
              ['LAS', 'Left Arm Spin'],
            ],
          ),
        ),
      ],
    ),
  ];

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  final List<GlobalKey> _sectionKeys = List.generate(17, (_) => GlobalKey());
  int _activeIndex = 0;
  int _scrollRequest = 0;
  bool _isProgrammaticScroll = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncActiveIndexWithScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_syncActiveIndexWithScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _syncActiveIndexWithScroll() {
    if (_isProgrammaticScroll || !mounted) return;
    final viewport = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.attached) return;
    int next = 0;
    for (int i = 0; i < _sectionKeys.length; i++) {
      final box = _sectionKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      if (top <= 12) next = i;
    }
    if (next != _activeIndex) setState(() => _activeIndex = next);
  }

  Future<void> _scrollToPoint(int index) async {
    final target = _sectionKeys[index].currentContext;
    if (target == null) return;
    final request = ++_scrollRequest;
    setState(() {
      _activeIndex = index;
      _isProgrammaticScroll = true;
    });
    try {
      await Scrollable.ensureVisible(
        target,
        alignment: 0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      if (mounted && request == _scrollRequest) {
        _isProgrammaticScroll = false;
        _syncActiveIndexWithScroll();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: MandalaBackground(
        animateContent: false,
        showParticle: false,
        backGroundColor: AppTheme.deepNavy,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              _Header(onBack: () {
                context.pop();
              }),
              const SizedBox(height: 6),
              const _OrnamentDivider(),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PointRail(
                      titles: [
                        for (final category in _categories)
                          for (final section in category.sections) section.title,
                      ],
                      activeIndex: _activeIndex,
                      onTap: _scrollToPoint,
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            key: _viewportKey,
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(10, 2, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final category in _categories)
                                  for (final section in category.sections)
                                    if (section.number != '17')
                                      KeyedSubtree(
                                        key: _sectionKeys[int.parse(section.number) - 1],
                                        child: Semantics(
                                          label: category.label,
                                          child: _RuleCard(section: section, accent: category.accent),
                                        ),
                                      )
                                    else
                                      Padding(
                                        key: _sectionKeys[16],
                                        padding: const EdgeInsets.only(top: 8),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                          child: _Glass(
                                            padding: const EdgeInsets.all(14),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                const Center(child: GoldenTitle(title: 'ABBREVIATIONS', fontSize: 18)),
                                                const SizedBox(height: 10),
                                                _RuleTableView(table: section.table!, accent: category.accent),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final VoidCallback onBack;

  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(AppImages.goldenStarLine, width: 50),
              const SizedBox(width: 10),
              Container(
                width: 240,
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
                  title: 'MINI AUCTION LITE',
                  fontSize: 20,
                ),
              ),
              const SizedBox(width: 10),
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(math.pi),
                child: Image.asset(AppImages.goldenStarLine, width: 50),
              ),
            ],
          ),
          // ================= RULE BOOK ICON =================

          Positioned(
            left: 5,
            top: 5,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  AppImages.ruleBookMenuIcon,
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                ),

                const SizedBox(width: 5),

                Text(
                  'RULE BOOK',
                  style: GoogleFonts.roboto(
                    color: AppTheme.borderGold,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: GestureDetector(
              onTap: onBack,
              child: Image.asset(AppImages.backMenuIcon, width: 40),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrnamentDivider extends StatelessWidget {
  const _OrnamentDivider();

  @override
  Widget build(BuildContext context) {
    Widget line({required bool leadTransparent}) => Expanded(
      child: Container(
        height: 1.2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: leadTransparent
                ? [Colors.transparent, AppTheme.borderGold.withValues(alpha: 0.7)]
                : [AppTheme.borderGold.withValues(alpha: 0.7), Colors.transparent],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          line(leadTransparent: true),
          const SizedBox(width: 8),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFFFDE08D), Color(0xFFFFD700)]),
              boxShadow: [BoxShadow(color: AppTheme.borderGold.withValues(alpha: 0.6), blurRadius: 6, spreadRadius: 1)],
            ),
          ),
          const SizedBox(width: 8),
          line(leadTransparent: false),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vertical page rail (left side) — "P1", "P2", "P3" ... one per category.
// Highlights the category currently in view and scrolls to a category when tapped.
// ---------------------------------------------------------------------------

class _PointRail extends StatelessWidget {
  final List<String> titles;
  final int activeIndex;
  final ValueChanged<int> onTap;

  const _PointRail({required this.titles, required this.activeIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (MediaQuery.sizeOf(context).width * 0.34).clamp(155.0, 270.0).toDouble(),
      margin: const EdgeInsets.only(left: 10, right: 4, bottom: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xff082F5D),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderGold, width: 1.5),
      ),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: titles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 3),
        itemBuilder: (context, index) {
          final active = index == activeIndex;
          final color = active ? const Color(0xff082F5D) : AppTheme.borderGold;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              constraints: const BoxConstraints(minHeight: 30),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: active ? AppTheme.borderGold : const Color(0xff082F5D),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 25,
                    child: Text('${index + 1}.', style: GoogleFonts.rajdhani(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: Text(
                      titles[index],
                      softWrap: true,
                      style: GoogleFonts.rajdhani(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Glass primitive — the one building block every panel is made from
// ---------------------------------------------------------------------------

class _Glass extends StatelessWidget {
  final Widget child;
  final double opacity;
  final EdgeInsets padding;
  final Color? tint;

  const _Glass({
    required this.child,
    this.opacity = 0.08,
    this.padding = EdgeInsets.zero,
  }) : tint = null;

  @override
  Widget build(BuildContext context) {
    final base = tint ?? Colors.white;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: base.withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppTheme.borderGold, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rule card
// ---------------------------------------------------------------------------

class _RuleCategory {
  final String label;
  final Color accent;
  final List<_RuleSection> sections;

  const _RuleCategory({required this.label, required this.accent, required this.sections});
}

class _RuleTable {
  final List<String> headers;
  final List<List<String>> rows;
  final bool highlightLastColumn;

  const _RuleTable({required this.headers, required this.rows, this.highlightLastColumn = false});
}

class _StatTile {
  final String label;
  final String value;
  final bool highlight;

  const _StatTile(this.label, this.value, {this.highlight = false});
}

class _RuleSection {
  final String number;
  final String title;
  final IconData? icon;
  final List<String> paragraphs;
  final List<String> bullets;
  final List<_StatTile> statTiles;
  final _RuleTable? table;
  final String? footnote;
  final bool emphasizeFootnote;

  const _RuleSection({
    required this.number,
    required this.title,
    this.icon,
    this.paragraphs = const [],
    this.bullets = const [],
    this.statTiles = const [],
    this.table,
    this.footnote,
    this.emphasizeFootnote = false,
  });
}

class _RuleCard extends StatelessWidget {
  final _RuleSection section;
  final Color accent;

  const _RuleCard({required this.section, required this.accent});

  @override
  Widget build(BuildContext context) {
    final hasBody = section.paragraphs.isNotEmpty ||
        section.bullets.isNotEmpty ||
        section.statTiles.isNotEmpty ||
        section.table != null ||
        section.footnote != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _Glass(
        opacity: 0.09,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        child: Stack(
          children: [
            // faint watermark icon, purely decorative
            if (section.icon != null)
              Positioned(
                right: -6,
                top: -6,
                child: Icon(section.icon, size: 54, color: accent.withValues(alpha: 0.07)),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [accent, accent.withValues(alpha: 0.75)],
                        ),
                        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 8, spreadRadius: 0.5)],
                      ),
                      child: Text(
                        section.number,
                        style: GoogleFonts.rajdhani(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        section.title,
                        style: GoogleFonts.rajdhani(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasBody) ...[
                  const SizedBox(height: 9),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [accent.withValues(alpha: 0.35), Colors.transparent]),
                    ),
                  ),
                  const SizedBox(height: 9),
                ],
                for (final p in section.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      p,
                      style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 12, height: 1.42, fontWeight: FontWeight.w500),
                    ),
                  ),
                if (section.statTiles.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3, bottom: 3),
                    child: _StatRow(tiles: section.statTiles, accent: accent),
                  ),
                if (section.bullets.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final b in section.bullets)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    b,
                                    style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 12, height: 1.35, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                if (section.table != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 3),
                    child: _RuleTableView(table: section.table!, accent: accent),
                  ),
                if (section.footnote != null) ...[
                  const SizedBox(height: 3),
                  _Footnote(text: section.footnote!, emphasize: section.emphasizeFootnote, accent: accent),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final List<_StatTile> tiles;
  final Color accent;

  const _StatRow({required this.tiles, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _StatTileView(tile: tiles[i], accent: accent)),
        ],
      ],
    );
  }
}

class _StatTileView extends StatelessWidget {
  final _StatTile tile;
  final Color accent;

  const _StatTileView({required this.tile, required this.accent});

  @override
  Widget build(BuildContext context) {
    final color = tile.highlight ? accent : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: tile.highlight ? accent.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Text(tile.value, style: GoogleFonts.rajdhani(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(
            tile.label,
            textAlign: TextAlign.center,
            style: GoogleFonts.rajdhani(color: Colors.white54, fontSize: 8.5, fontWeight: FontWeight.w700, letterSpacing: 0.4),
          ),
        ],
      ),
    );
  }
}

class _RuleTableView extends StatelessWidget {
  final _RuleTable table;
  final Color accent;

  const _RuleTableView({required this.table, required this.accent});

  @override
  Widget build(BuildContext context) {
    final lastIndex = table.headers.length - 1;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        color: Colors.white.withValues(alpha: 0.03),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder(horizontalInside: BorderSide(color: Colors.white.withValues(alpha: 0.07))),
        columnWidths: table.headers.length == 2 ? const {0: FlexColumnWidth(1.4), 1: FlexColumnWidth(1)} : null,
        children: [
          TableRow(
            decoration: BoxDecoration(color: accent.withValues(alpha: 0.14)),
            children: [
              for (final h in table.headers)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  child: Text(
                    h.toUpperCase(),
                    style: GoogleFonts.rajdhani(color: accent, fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.4),
                  ),
                ),
            ],
          ),
          for (int i = 0; i < table.rows.length; i++)
            TableRow(
              children: [
                for (int j = 0; j < table.rows[i].length; j++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    child: Text(
                      table.rows[i][j],
                      style: GoogleFonts.rajdhani(
                        color: table.highlightLastColumn && j == lastIndex ? accent : Colors.white.withValues(alpha: 0.86),
                        fontSize: 11.5,
                        fontWeight: table.highlightLastColumn && j == lastIndex ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  final String text;
  final bool emphasize;
  final Color accent;

  const _Footnote({required this.text, required this.emphasize, required this.accent});

  @override
  Widget build(BuildContext context) {
    final color = emphasize ? const Color(0xFFFF6F6B) : Colors.white60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: emphasize ? const Color(0xFFFF6F6B).withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: emphasize ? const Color(0xFFFF6F6B).withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(emphasize ? Icons.warning_amber_rounded : Icons.info_outline, size: 13, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.rajdhani(
                color: color,
                fontSize: 11,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                fontStyle: FontStyle.italic,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

