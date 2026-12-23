import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hinges_frontend/core/presentation/widgets/cancel_header.dart';
import 'package:hinges_frontend/core/utils/so_loud.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette, HomeFunctionalIcons;

/// RI1 — Mini Auction Lite rule instructions.
/// K: shared rule-book icon and matching gold.
/// F: safe, scrollable, responsive layout.
/// L: exact Mini Auction Lite palette from the Home Screen.
class RuleInstructionDialog extends StatelessWidget {
  final String title;
  final String description;
  // H: false by default to protect all active-game dialog callers.
  // Set true only from the common/pre-game flow before auction gameplay begins.
  final bool useCommonFeedback;

  const RuleInstructionDialog({
    super.key,
    required this.title,
    required this.description,
    this.useCommonFeedback = false,
  });

  static const gold = Color(0xFFF4D58B);

  static const List<_RuleSection> _sections = [
    _RuleSection(
      title: 'GENERAL ALLOCATION',
      icon: Icons.group_work_rounded,
      rules: [
        'Each user will be randomly assigned a Franchise upon entering the auction room.',
        'The Total Purse spent and the combined ratings of pre-selected players will be the same for all users.',
      ],
    ),
    _RuleSection(
      title: 'PURSE & BIDDING',
      icon: Icons.gavel_rounded,
      rules: [
        'Each user will have a Remaining Purse of ₹25 Crore for the auction.',
        'Each successful Bid increases the current price by ₹0.25 Crore (₹25 Lakh).',
        "The Auctioneer's decision is final.",
        'Users cannot Bid beyond their Remaining Purse.',
      ],
    ),
    _RuleSection(
      title: 'SQUAD BUILDING (5 EMPTY SLOTS)',
      icon: Icons.groups_rounded,
      rules: [
        'Fill 5 slots: 1 batsman, 1 wicket-keeper, 2 all-rounders and 1 bowler.',
        'Player categories: 2 Indian Capped Players (ICP), 2 Foreign Players (FP) and 1 Indian Uncapped Player (IUP).',
        'The completed squad must include all four bowling variations across its all-rounders and bowlers: Right Arm Fast (RAF), Left Arm Fast (LAF), Right Arm Spin (RAS) and Left Arm Spin (LAS). Any two are already filled; complete the remaining two during the auction.',
        'Users cannot Bid for players when the corresponding squad slots are already filled.',
      ],
    ),
    _RuleSection(
      title: 'ROUNDS & STRATEGY',
      icon: Icons.layers_rounded,
      rules: [
        'The auction consists of 5 rounds. The first four rounds use the Batsmen, Wicket-Keepers, All-Rounders and Bowlers sets in a randomised order. Round 5 is always the Accelerated Set.',
        'View upcoming players in the "PLAYERS SET" to plan your strategy.',
        'View a Franchise squad by tapping its logo in the auction room.',
      ],
    ),
    _RuleSection(
      title: 'QUALIFICATION & WINNING',
      icon: Icons.emoji_events_rounded,
      rules: [
        'Users must satisfy ALL criteria to qualify for the final rankings.',
        'Qualified users are ranked in descending order of their Final Squad Ratings.',
        'Tie-breakers: If Final Squad Ratings are equal, the higher Remaining Purse ranks first. If both are equal, the higher rating of the highest-rated Indian Capped Player (ICP) determines the ranking.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AuctionModePalette.of(AuctionModeEnum.miniAuctionLite);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.5),
              radius: 1.2,
              colors: [palette.base, palette.dark],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 360;
                final horizontal = constraints.maxWidth < 600 ? 12.0 : 20.0;
                return Column(
                  children: [
                    if (useCommonFeedback)
                      _buildPreGameHeader(context, palette)
                    else ...[
                      // Preserve the original in-game CancelHeader callback.
                      SizedBox(height: compact ? 2 : 8),
                      const CancelHeader(),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontal,
                          vertical: compact ? 3 : 8,
                        ),
                        child: Center(
                          child: _buildTitle(
                            palette,
                            height: compact ? 36 : 46,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              horizontal, 4, horizontal, 12,
                            ),
                            itemCount: _sections.length,
                            itemBuilder: (context, index) =>
                                _buildSectionCard(_sections[index], palette),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // I exemption: approved 8px header gap (54px row, 38px title).
  // Common pre-game header uses symmetric side space.
  // Gameplay callers retain their existing CancelHeader and dismissal path.
  Widget _buildPreGameHeader(BuildContext context, AuctionModePalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 54,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(50.0, constraints.maxWidth * .22);
            return Row(
              children: [
                SizedBox(width: side),
                Expanded(
                  child: Center(child: _buildTitle(palette, height: 38)),
                ),
                Semantics(
                  button: true,
                  label: 'Close rule instructions',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      // This branch can only be built with the explicit opt-in.
                      playCommonButtonFeedback(CommonButtonFeedback.navigation);
                      Navigator.of(context).pop();
                    },
                    child: SizedBox(
                      width: side,
                      height: 50,
                      child: Icon(Icons.close_rounded,
                          color: gold, size: math.min(40.0, side)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitle(AuctionModePalette palette, {required double height}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: _InstructionHn2Painter(palette),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inset = math.min(32.0, constraints.maxWidth * .13);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: inset, vertical: 4),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(HomeFunctionalIcons.ruleBook,
                            color: HomeFunctionalIcons.color, size: 23),
                        const SizedBox(width: 10),
                        Text(
                          title.toUpperCase(),
                          maxLines: 1,
                          softWrap: false,
                          style: GoogleFonts.cinzel(
                            color: gold,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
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
    );
  }

  Widget _buildSectionCard(
      _RuleSection section,
      AuctionModePalette palette,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomPaint(
        painter: _RuleFramePainter(
          accent: palette.accent,
          top: palette.base,
          bottom: palette.dark,
          cut: 10,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(section.icon, color: gold, size: 21),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.title,
                      style: GoogleFonts.oxanium(
                        color: gold,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(
                color: palette.accent.withValues(alpha: 0.45),
                height: 16,
                thickness: 0.8,
              ),
              ...section.rules.map((rule) => _buildRuleItem(rule, palette)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleItem(String rule, AuctionModePalette palette) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, color: palette.accent, size: 6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              rule,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleSection {
  final String title;
  final IconData icon;
  final List<String> rules;

  const _RuleSection({
    required this.title,
    required this.icon,
    required this.rules,
  });
}

class _RuleFramePainter extends CustomPainter {
  final Color accent;
  final Color top;
  final Color bottom;
  final double cut;

  const _RuleFramePainter({
    required this.accent,
    required this.top,
    required this.bottom,
    required this.cut,
  });

  Path _outline(Rect r, double corner) {
    final c = corner.clamp(0.0, r.shortestSide / 2).toDouble();
    return Path()
      ..moveTo(r.left + c, r.top)
      ..lineTo(r.right - c, r.top)
      ..lineTo(r.right, r.top + c)
      ..lineTo(r.right, r.bottom - c)
      ..lineTo(r.right - c, r.bottom)
      ..lineTo(r.left + c, r.bottom)
      ..lineTo(r.left, r.bottom - c)
      ..lineTo(r.left, r.top + c)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 2 || size.height <= 2) return;
    final rect = Offset.zero & size;
    final outline = _outline(rect.deflate(1), cut);
    canvas.drawPath(
      outline,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
    canvas.drawPath(
      outline,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );


  }

  @override
  bool shouldRepaint(covariant _RuleFramePainter oldDelegate) =>
      oldDelegate.accent != accent ||
          oldDelegate.top != top ||
          oldDelegate.bottom != bottom ||
          oldDelegate.cut != cut;
}

// G/I — HN2 header, retaining the approved MAL background and gold accents.
class _InstructionHn2Painter extends CustomPainter {
  final AuctionModePalette palette;
  const _InstructionHn2Painter(this.palette);
  Color get accent => RuleInstructionDialog.gold;
  Color get base => palette.base;
  Color get dark => palette.dark;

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
      ..color = RuleInstructionDialog.gold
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
  bool shouldRepaint(covariant _InstructionHn2Painter oldDelegate) => oldDelegate.palette != palette;
}
