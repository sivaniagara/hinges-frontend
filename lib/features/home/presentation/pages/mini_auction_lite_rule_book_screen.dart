import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette, HomeFunctionalIcons;

// MAL-R1 — L: share the exact palette from the Home Screen.
final AuctionModePalette _malPalette =
AuctionModePalette.of(AuctionModeEnum.miniAuctionLite);
const Color _ruleGold = Color(0xFFF4D58B);

/// Rule book detail screen for "Mini Auction Lite".
///
/// MAL-R1: Crimson Championship with H6 Golden Circuit background.
class MiniAuctionLiteRuleBookScreen extends StatefulWidget {
  const MiniAuctionLiteRuleBookScreen({super.key});

  @override
  State<MiniAuctionLiteRuleBookScreen> createState() => _RuleBookScreenState();
}

class _RuleBookScreenState extends State<MiniAuctionLiteRuleBookScreen> {
  static final List<_RuleCategory> _categories = [
    _RuleCategory(
      label: 'OVERVIEW',
      accent: _malPalette.accent,
      sections: [
        _RuleSection(
          number: '1',
          title: 'Match Format',
          icon: Icons.groups_rounded,
          paragraphs: [
            'Mini Auction Lite is a multiplayer cricket auction in which five users compete simultaneously. Each auction room consists of five participants, with each participant representing one randomly allocated Franchise.',
          ],
        ),
        _RuleSection(
          number: '2',
          title: 'Franchise Allocation',
          icon: Icons.shield_outlined,
          paragraphs: [
            'A total of 10 Franchises are available in the game. At the beginning of each auction, 5 Franchises are randomly assigned to the participating users. Each user represents only the Franchise allocated to them for that auction.',
          ],
        ),
      ],
    ),
    _RuleCategory(
      label: 'SQUAD & BOWLING',
      accent: _malPalette.accent,
      sections: [
        _RuleSection(
          number: '3',
          title: 'Squad Status',
          icon: Icons.assignment_outlined,
          paragraphs: [
            'Every Franchise begins the auction with a partially completed squad: 12 total player slots, 7 already filled, and 5 to be filled during the auction.',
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
          icon: Icons.grid_view_rounded,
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
          icon: Icons.layers_outlined,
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
          icon: Icons.sports_cricket_outlined,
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
          icon: Icons.format_list_numbered_rounded,
          paragraphs: [
            'The auction consists of 5 rounds. Rounds 1 to 4 consist of role-based player sets, randomised for every auction room:',
          ],
          bullets: const ['Batsmen Set', 'Wicket-Keepers Set', 'All-Rounders Set', 'Bowlers Set'],
          footnote: 'Round 5 is always the Accelerated Set and is fixed as the final round. A 30-second Round Break is provided after each round to review squads and plan strategy.',
        ),
        _RuleSection(
          number: '8',
          title: 'Player Information',
          icon: Icons.badge_outlined,
          paragraphs: ['The following information is provided for every player during the auction:'],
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
      accent: _malPalette.accent,
      sections: [
        _RuleSection(
          number: '9',
          title: 'Bidding Rules',
          icon: Icons.gavel_rounded,
          paragraphs: ['Each successful Bid increases the player\'s price by ₹0.25 Crore (₹25 Lakh). Users:'],
          bullets: const [
            'Cannot Bid beyond their Remaining Purse.',
            'Cannot purchase players for already completed squad slots.',
            'Must maintain sufficient purse throughout the auction.',
            'Must ensure every purchase contributes towards mandatory squad requirements.',
          ],
          footnote: 'Any invalid Bid shall not be accepted by the Auctioneer.',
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
          footnote: 'Only Qualified users shall be eligible to appear in the final rankings and compete for prizes.',
          emphasizeFootnote: true,
        ),
        _RuleSection(
          number: '11',
          title: 'Accelerated Set',
          icon: Icons.fast_forward_rounded,
          paragraphs: [
            'The fifth and final round is known as the Accelerated Set. It is the final opportunity to complete any remaining squad requirements before the auction concludes.',
            'Users are encouraged to strategically manage their purse during earlier rounds so they can effectively utilise the Accelerated Set if required.',
          ],
        ),
        _RuleSection(
          number: '12',
          title: 'Disqualification',
          icon: Icons.cancel_outlined,
          paragraphs: ['A user shall be Disqualified if:'],
          bullets: const [
            'One or more required squad slots remain incomplete.',
            'Any mandatory role requirement is not satisfied.',
            'Any mandatory player category requirement is not fulfilled.',
            'The mandatory bowling combination requirements are not met.',
            'The squad violates any auction rule or eligibility requirement.',
          ],
          footnote: 'Disqualified users shall not be considered for rankings or prizes.',
          emphasizeFootnote: true,
        ),
      ],
    ),
    _RuleCategory(
      label: 'RESULTS & PRIZES',
      accent: _malPalette.accent,
      sections: [
        _RuleSection(
          number: '13',
          title: 'Prize Eligibility',
          icon: Icons.card_giftcard_rounded,
          paragraphs: [
            'Only users who successfully qualify before the completion of the auction shall be eligible for prizes. Disqualified users shall not receive any prizes regardless of:',
          ],
          bullets: const ['Final Squad Rating', 'Remaining Purse', 'Number of Players Purchased', 'Individual Player Ratings'],
        ),
        _RuleSection(
          number: '14',
          title: 'Points Table',
          icon: Icons.leaderboard_outlined,
          paragraphs: ['The Points Table displays live standings of all participating users and their Franchises throughout the auction, determined based on:'],
          bullets: const ['Total Squad Rating', 'Remaining Purse'],
          footnote: 'The Points Table updates in real time as users purchase players. Monitor it regularly to adjust your bidding strategy.',
        ),
        _RuleSection(
          number: '15',
          title: 'Result',
          icon: Icons.emoji_events_rounded,
          paragraphs: ['Once the auction concludes, only Qualified users are considered for final rankings, determined using the following order of priority:'],
          bullets: const [
            'Primary Criteria: Ranked by Final Squad Rating. The top three receive Gold, Silver and Bronze, respectively.',
            'Tie-Breaker 1: If Final Squad Ratings are equal, the user with the higher Remaining Purse ranks higher.',
            'Tie-Breaker 2: If both are equal, the highest-rated Indian Capped Player (ICP) determines the ranking.',
          ],
          footnote: 'Build squads with higher-rated players while managing your purse efficiently throughout the auction.',
        ),
        _RuleSection(
          number: '16',
          title: "Auctioneer's Decision",
          icon: Icons.balance_rounded,
          paragraphs: [
            "The Auctioneer's decisions regarding auction proceedings, Bid acceptance, player allocation, rule interpretation, technical validations, qualification, final rankings, and result declaration shall be final and binding on all participating users.",
          ],
        ),
        _RuleSection(
          number: '17',
          title: 'Abbreviations',
          icon: HomeFunctionalIcons.ruleBook,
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
  final List<GlobalKey> _sectionKeys = List.generate(
    _categories.fold<int>(0, (count, category) => count + category.sections.length),
        (_) => GlobalKey(),
  );
  int _activeIndex = 0;
  int _scrollRequest = 0;
  bool _isProgrammaticScroll = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scheduleActiveSync);
    _scheduleActiveSync();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scheduleActiveSync);
    _scrollController.dispose();
    super.dispose();
  }

  // Read section positions after layout, coalescing fast scroll events.
  void _scheduleActiveSync() {
    if (!mounted || _syncScheduled || _isProgrammaticScroll) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (mounted) _syncActiveIndexWithScroll();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _syncActiveIndexWithScroll() {
    if (_isProgrammaticScroll || !mounted || !_scrollController.hasClients) {
      return;
    }
    final viewport = _viewportKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.attached || !viewport.hasSize) {
      return;
    }
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return;
    int next = 0;

    if (position.maxScrollExtent > position.minScrollExtent &&
        position.extentAfter <= 1) {
      // At the very bottom always highlight the final point.
      next = _sectionKeys.length - 1;
    } else {
      for (int i = 0; i < _sectionKeys.length; i++) {
        final box = _sectionKeys[i].currentContext?.findRenderObject();
        if (box is! RenderBox || !box.attached || !box.hasSize) continue;

        final top = viewport.globalToLocal(box.localToGlobal(Offset.zero)).dy;
        // Keep selection based on the visible heading at the top.
        if (top <= 12) next = i;
      }
    }
    if (next != _activeIndex) setState(() => _activeIndex = next);
  }

  Future<void> _scrollToPoint(int index) async {
    final target = _sectionKeys[index].currentContext;
    if (target == null || !mounted) return;
    playCommonButtonFeedback(CommonButtonFeedback.standard);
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
        _scheduleActiveSync();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: CustomPaint(
        painter: _GoldenCircuitPainter(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _Header(onBack: () {
                  playCommonButtonFeedback(CommonButtonFeedback.navigation);
                  context.pop();
                }),
                const SizedBox(height: 6),
                const _OrnamentDivider(),
                const SizedBox(height: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final compact = width < 560;
                      final railWidth = compact
                          ? (width * .32).clamp(80.0, 160.0).toDouble()
                          : (width * .30).clamp(155.0, 270.0).toDouble();
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _PointRail(
                            width: railWidth,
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
                                return SizedBox.expand(
                                  key: _viewportKey,
                                  child: SingleChildScrollView(
                                    controller: _scrollController,
                                    primary: false,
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
                                                  child: _RulePanel(
                                                    accent: category.accent,
                                                    padding: const EdgeInsets.all(14),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                                      children: [
                                                        Center(
                                                          child: FittedBox(
                                                            fit: BoxFit.scaleDown,
                                                            child: Row(
                                                              mainAxisSize: MainAxisSize.min,
                                                              children: [
                                                                _RulePointIcon(section: section, size: 22, color: _ruleGold),
                                                                const SizedBox(width: 8),
                                                                Text('ABBREVIATIONS', style: GoogleFonts.oxanium(color: category.accent, fontSize: 15, fontWeight: FontWeight.w700)),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 10),
                                                        _RuleTableView(table: section.table!, accent: category.accent),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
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
    // I exemption: approved 8px top gap (54px row, 38px HN2),
    // 10px side margins and symmetric reservations. K: retain the
    // 40px Return glyph and original 50px hit area; O is Home-only.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // With the separate label removed, reserve only the Return
          // control width on each side and give the longer title more room.
          final sideWidth = math.min(50.0, constraints.maxWidth * .20);
          final hitWidth = sideWidth;
          return SizedBox(
            height: 54,
            child: Row(
              children: [
                SizedBox(width: sideWidth),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: CustomPaint(
                          painter: _InfoTitlePainter(),
                          child: LayoutBuilder(
                            builder: (context, headerConstraints) {
                              final inset = math.min(
                                32.0, headerConstraints.maxWidth * .13,
                              );
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: inset, vertical: 4,
                                ),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.gavel_rounded,
                                          size: 22,
                                          color: _malPalette.accent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'MINI AUCTION LITE RULE BOOK',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: GoogleFonts.cinzel(
                                            color: _ruleGold,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          HomeFunctionalIcons.ruleBook,
                                          size: 22,
                                          color: _ruleGold,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: sideWidth,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      button: true,
                      label: 'Return',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onBack,
                        child: SizedBox(
                          width: hitWidth,
                          height: 50,
                          child: Icon(Icons.arrow_back_rounded,
                              size: math.min(40.0, hitWidth),
                              color: HomeFunctionalIcons.color),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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

class _PointRail extends StatefulWidget {
  final double width;
  final List<String> titles;
  final int activeIndex;
  final ValueChanged<int> onTap;

  const _PointRail({
    required this.width,
    required this.titles,
    required this.activeIndex,
    required this.onTap,
  });

  @override
  State<_PointRail> createState() => _PointRailState();
}

class _PointRailState extends State<_PointRail> {
  final GlobalKey _railViewportKey = GlobalKey();
  late List<GlobalKey> _pointKeys;
  bool _revealScheduled = false;

  @override
  void initState() {
    super.initState();
    _pointKeys = List.generate(widget.titles.length, (_) => GlobalKey());
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant _PointRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.titles.length != widget.titles.length) {
      _pointKeys = List.generate(widget.titles.length, (_) => GlobalKey());
    }
    if (oldWidget.activeIndex != widget.activeIndex ||
        oldWidget.width != widget.width ||
        oldWidget.titles.length != widget.titles.length) {
      _scheduleReveal();
    }
  }

  // The left rail has only 17 small rows. Build them all so a far-away
  // heading has a render object even when it is currently off-screen.
  // No fixed row-height assumption: wrapping titles retain their own height.
  void _scheduleReveal() {
    if (_revealScheduled) return;
    _revealScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealScheduled = false;
      if (!mounted) return;
      final index = widget.activeIndex;
      if (index < 0 || index >= _pointKeys.length) return;

      final target = _pointKeys[index].currentContext;
      final item = target?.findRenderObject();
      final viewport = _railViewportKey.currentContext?.findRenderObject();
      if (target == null ||
          item is! RenderBox || !item.attached || !item.hasSize ||
          viewport is! RenderBox || !viewport.attached || !viewport.hasSize) {
        return;
      }
      final top = viewport.globalToLocal(item.localToGlobal(Offset.zero)).dy;
      final bottom = top + item.size.height;
      if (top >= -0.5 && bottom <= viewport.size.height + 0.5) return;

      // Only scroll if the active point leaves the visible rail. A jump
      // avoids queued animations while the user rapidly scrolls the right.
      // This scroll is independent of the right-side content controller.
      Scrollable.ensureVisible(
        target,
        alignment: top < 0 ? 0 : 1,
        duration: Duration.zero,
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      margin: const EdgeInsets.only(left: 10, right: 4, bottom: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _malPalette.dark,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _malPalette.accent, width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: _malPalette.base,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: _malPalette.accent, width: .8),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'POINT ${(widget.activeIndex + 1).toString().padLeft(2, '0')} / ${widget.titles.length}',
                  style: GoogleFonts.robotoCondensed(
                    color: AppTheme.borderGold,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: SizedBox.expand(
              key: _railViewportKey,
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int index = 0; index < widget.titles.length; index++) ...[
                      if (index != 0) const SizedBox(height: 3),
                      Builder(builder: (context) {
                        final active = index == widget.activeIndex;
                        final color = active ? _malPalette.dark : _ruleGold;
                        return GestureDetector(
                          key: _pointKeys[index],
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onTap(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                            decoration: BoxDecoration(
                              color: active ? _malPalette.accent : _malPalette.base,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: widget.width < 120 ? 19 : 25,
                                  child: Text('${index + 1}.', style: GoogleFonts.oxanium(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
                                ),
                                Expanded(
                                  child: Text(
                                    widget.titles[index],
                                    softWrap: true,
                                    style: GoogleFonts.oxanium(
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
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Championship rule panels
// ---------------------------------------------------------------------------

class _RulePanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color accent;
  const _RulePanel({required this.child, required this.accent, this.padding = EdgeInsets.zero});
  @override
  Widget build(BuildContext context) {
    final base = _malPalette.base;
    return CustomPaint(painter: _HomeTilePainter(base, accent),
        child: Padding(padding: padding, child: child));
  }
}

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

// RI2 — consistent visible gold rule icons plus the original faint
// watermark. A cricket ball with a stitched seam replaces the baseball.
class _RulePointIcon extends StatelessWidget {
  final _RuleSection section;
  final double size;
  final Color color;

  const _RulePointIcon({required this.section, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    if (section.number == '6') {
      return ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _CricketBallIconPainter(color)),
        ),
      );
    }
    return Icon(section.icon, size: size, color: color);
  }
}

class _CricketBallIconPainter extends CustomPainter {
  final Color color;
  const _CricketBallIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final side = size.shortestSide;
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(side / 40);
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(20, 20), 16, outline);
    final seam = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()
      ..moveTo(7, 10)
      ..quadraticBezierTo(10, 25, 30, 33)
      ..moveTo(11, 7)
      ..quadraticBezierTo(15, 23, 33, 29), seam);
    final stitch = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final pair in const [
      [Offset(10, 14), Offset(14, 12)],
      [Offset(13, 20), Offset(17, 18)],
      [Offset(17, 25), Offset(21, 23)],
      [Offset(23, 29), Offset(26, 26)],
    ]) {
      canvas.drawLine(pair[0], pair[1], stitch);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CricketBallIconPainter oldDelegate) =>
      oldDelegate.color != color;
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
      child: _RulePanel(
        accent: accent,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        child: Stack(
          children: [
            // faint watermark icon, purely decorative
            if (section.icon != null)
              Positioned(
                right: -6,
                top: -6,
                child: _RulePointIcon(section: section, size: 54, color: accent.withValues(alpha: 0.07)),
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
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [accent, accent.withValues(alpha: 0.75)],
                        ),
                      ),
                      child: Text(
                        section.number.padLeft(2, '0'),
                        style: GoogleFonts.oxanium(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _RulePointIcon(section: section, size: 22, color: _ruleGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        section.title.toUpperCase(),
                        style: GoogleFonts.oxanium(
                          color: accent,
                          fontSize: 15,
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
                      style: GoogleFonts.montserrat(color: Colors.white, fontSize: 12, height: 1.42, fontWeight: FontWeight.w500),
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
                                    style: GoogleFonts.montserrat(color: Colors.white, fontSize: 12, height: 1.35, fontWeight: FontWeight.w500),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 480 ? 4 : (width >= 164 ? 2 : 1);
        const gap = 8.0;
        final tileWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: tileWidth,
                child: _StatTileView(tile: tile, accent: accent, referenceTiles: tiles),
              ),
          ],
        );
      },
    );
  }
}

class _StatTileView extends StatelessWidget {
  final _StatTile tile;
  final Color accent;

  final List<_StatTile> referenceTiles;
  const _StatTileView({
    required this.tile,
    required this.accent,
    required this.referenceTiles,
  });

  @override
  Widget build(BuildContext context) {
    const color = _ruleGold;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: tile.highlight ? accent.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final value in {for (final t in referenceTiles) t.value, tile.value})
                  Visibility(
                    visible: value == tile.value,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Text(value, maxLines: 1, softWrap: false,
                        style: GoogleFonts.robotoCondensed(
                            color: color, fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Stack(
            alignment: Alignment.center,
            children: [
              for (final label in {for (final t in referenceTiles) t.label, tile.label})
                Visibility(
                  visible: label == tile.label,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: GoogleFonts.montserrat(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
                  ),
                ),
            ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = table.headers.length == 2 ? 260.0 : 360.0;
        final width = constraints.maxWidth < minWidth
            ? minWidth : constraints.maxWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                color: Colors.white.withValues(alpha: 0.03),
              ),
              clipBehavior: Clip.antiAlias,
              child: Table(
                border: TableBorder(horizontalInside: BorderSide(color: Colors.white.withValues(alpha: 0.07))),
                columnWidths: table.headers.length == 2
                    ? const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1.5)}
                    : const {0: FlexColumnWidth(2.1)},
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.14)),
                    children: [
                      for (final h in table.headers)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          child: Text(
                            h.toUpperCase(),
                            style: GoogleFonts.montserrat(color: _ruleGold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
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
                              style: GoogleFonts.montserrat(
                                color: table.highlightLastColumn && j == lastIndex ? _ruleGold : Colors.white.withValues(alpha: 0.86),
                                fontSize: 11.5,
                                fontWeight: table.highlightLastColumn && j == lastIndex ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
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
              style: GoogleFonts.montserrat(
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

class _GoldenCircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [_malPalette.base, _malPalette.dark],
    ).createShader(rect));
    final line = Paint()..color = const Color(0xFFD9B76A).withValues(alpha: .16)
      ..style = PaintingStyle.stroke..strokeWidth = .8;
    final node = Paint()..color = const Color(0xFFD9B76A).withValues(alpha: .30);
    canvas.save();
    canvas.clipRect(rect);
    for (final mirror in [false, true]) {
      canvas.save();
      if (mirror) { canvas.translate(size.width, size.height); canvas.rotate(3.141592653589793); }
      for (int i = 0; i < 8; i++) {
        final y = size.height * (i + .5) / 8;
        final x = size.width * (.08 + (i % 4) * .025);
        final end = size.width * (.23 + (i % 3) * .025);
        final dy = size.height * .055;
        canvas.drawPath(Path()..moveTo(0, y)..lineTo(x, y)
          ..lineTo(x + dy, y + dy)..lineTo(end, y + dy), line);
        canvas.drawCircle(Offset(end, y + dy), 2, node);
      }
      canvas.restore();
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _GoldenCircuitPainter oldDelegate) => false;
}

class _HomeTilePainter extends CustomPainter {
  final Color base, accent;
  _HomeTilePainter(this.base, this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const c = 10.0;
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, _malPalette.dark])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
      ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
    canvas.drawPath(corners, p..strokeWidth = 2);
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.base != base || oldDelegate.accent != accent;
}

// W — HN2, retaining MAL colours.
class _InfoTitlePainter extends CustomPainter {
  Color get accent => _malPalette.accent;
  Color get base => _malPalette.base;
  Color get dark => _malPalette.dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 32 || h < 12) return;

    final notch = (h * .19).clamp(2.0, w * .08).toDouble();
    final step = h * .22;
    final left = 1.0;
    final right = w - 1;
    final top = 1.0;
    final bottom = h - 1;

    final outer = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, top + step)
      ..lineTo(right - notch, top + step)
      ..lineTo(right - notch, bottom - step)
      ..lineTo(right, bottom - step)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, bottom - step)
      ..lineTo(left + notch, bottom - step)
      ..lineTo(left + notch, top + step)
      ..lineTo(left, top + step)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, dark],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.miter,
    );

    // W: slim upper and lower inset rails.
    final railInset = (h * .50).clamp(5.0, w * .20).toDouble();
    final railY = h * .14;
    final railPaint = Paint()
      ..color = accent.withValues(alpha: .78)
      ..strokeWidth = .65;
    canvas.drawLine(
      Offset(railInset, railY),
      Offset(w - railInset, railY),
      railPaint,
    );
    canvas.drawLine(
      Offset(railInset, h - railY),
      Offset(w - railInset, h - railY),
      railPaint,
    );

    // Matching vertical championship accents.
    final sideX = left + notch + h * .13;
    final sidePaint = Paint()
      ..color = _ruleGold
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    for (final x in [sideX, w - sideX]) {
      canvas.drawLine(
        Offset(x, h * .27),
        Offset(x, h * .73),
        sidePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) => false;
}
