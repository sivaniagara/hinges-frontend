import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../pages/mini_auction_screen_lite.dart';
import 'golden_dialog.dart';

/// The caller owns navigation and ad processing, not this dialog.
enum InsufficientCoinsAction { buyCoins, watchAd, close }

class InsufficientCoinsDialog extends StatefulWidget {
  // Optional to keep earlier close-only call sites compatible.
  final int? availableCoins;
  final int? entryFee;

  // CS3: report the visible Watch Ad glyph centre before the popup closes.
  // Optional to preserve the existing action result and legacy callers.
  final ValueChanged<Offset>? onWatchAdOrigin;

  const InsufficientCoinsDialog({
    super.key,
    this.availableCoins,
    this.entryFee,
    this.onWatchAdOrigin,
  });

  @override
  State<InsufficientCoinsDialog> createState() =>
      _InsufficientCoinsDialogState();
}

class _InsufficientCoinsDialogState extends State<InsufficientCoinsDialog> {
  bool _resolved = false;
  final GlobalKey _watchAdIconKey = GlobalKey(
    debugLabel: 'IC2 Watch Ad icon',
  );

  void _choose(InsufficientCoinsAction action) {
    if (_resolved || ModalRoute.of(context)?.isCurrent == false) return;
    _resolved = true;

    if (action == InsufficientCoinsAction.watchAd) {
      final box = _watchAdIconKey.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        final origin = box.localToGlobal(box.size.center(Offset.zero));
        if (origin.dx.isFinite && origin.dy.isFinite) {
          widget.onWatchAdOrigin?.call(origin);
        }
      }
    }

    playCommonButtonFeedback(
      action == InsufficientCoinsAction.watchAd
          ? CommonButtonFeedback.confirmation
          : CommonButtonFeedback.navigation,
    );
    if (widget.availableCoins == null || widget.entryFee == null) {
      Navigator.pop(context);
    } else {
      Navigator.pop(context, action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.availableCoins;
    final fee = widget.entryFee;
    final hasAmounts = balance != null && fee != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: CustomPaint(
        painter: const _ICPanelPainter(),
        child: Padding(
          // I: keep 14 logical px above the IC2 heading, outside scaling.
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 378,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // IC2 exemption: no HN2 title plate for this dialog.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppTheme.borderGold, size: 25),
                      const SizedBox(width: 10),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'INSUFFICIENT COINS',
                            style: GoogleFonts.cinzel(
                              color: AppTheme.borderGold,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.warning_amber_rounded,
                          color: AppTheme.borderGold, size: 25),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const SizedBox.square(
                    dimension: 42,
                    child: CustomPaint(painter: MiniAuctionLiteCoinPainter()),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "You don't have enough coins to enter this room.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  if (balance != null && fee != null) ...[
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFF07182D).withValues(alpha: .65),
                        border: Border.all(
                          color: AppTheme.borderGold.withValues(alpha: .35),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: Column(
                          children: [
                            _amountRow('AVAILABLE COINS', balance),
                            _amountRow('ENTRY FEE', fee),
                            Divider(
                              color: AppTheme.borderGold.withValues(alpha: .3),
                              thickness: .75,
                              height: 8,
                            ),
                            _amountRow(
                              'ADDITIONAL COINS NEEDED',
                              math.max(0, fee - balance),
                              valueColor: const Color(0xFFFFA0A0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (hasAmounts)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _ICActionButton(
                            label: 'BUY COINS',
                            icon: HomeFunctionalIcons.shop,
                            onTap: () => _choose(InsufficientCoinsAction.buyCoins),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ICActionButton(
                            label: 'WATCH AD',
                            icon: HomeFunctionalIcons.rewards,
                            iconKey: _watchAdIconKey,
                            onTap: () => _choose(InsufficientCoinsAction.watchAd),
                            tooltip: 'Watch an ad to earn 200 coins',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ICActionButton(
                            label: 'CLOSE',
                            icon: Icons.close_rounded,
                            onTap: () => _choose(InsufficientCoinsAction.close),
                          ),
                        ),
                      ],
                    )
                  else
                    SizedBox(
                      width: 120,
                      child: _ICActionButton(
                        label: 'CLOSE',
                        icon: Icons.close_rounded,
                        onTap: () => _choose(InsufficientCoinsAction.close),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _amountRow(
      String label,
      int amount, {
        Color valueColor = AppTheme.borderGold,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              softWrap: true,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(
                      dimension: 16,
                      child: CustomPaint(painter: MiniAuctionLiteCoinPainter()),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      formatRoomCoins(amount),
                      style: GoogleFonts.robotoCondensed(
                        color: valueColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

/// One identical component for each IC2 action.
class _ICActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final GlobalKey? iconKey;

  const _ICActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? label,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 60,
            child: CustomPaint(
              painter: const _ICButtonPainter(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      key: iconKey,
                      color: AppTheme.borderGold,
                      size: 22,
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: GoogleFonts.oxanium(
                          color: AppTheme.borderGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _icOutline(Size size, double cut) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(cut, 1)
    ..lineTo(w - cut, 1)
    ..lineTo(w - 1, cut)
    ..lineTo(w - 1, h - cut)
    ..lineTo(w - cut, h - 1)
    ..lineTo(cut, h - 1)
    ..lineTo(1, h - cut)
    ..lineTo(1, cut)
    ..close();
}

class _ICPanelPainter extends CustomPainter {
  const _ICPanelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 28) return;
    final path = _icOutline(size, 14);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF164477), Color(0xFF08172F)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.borderGold
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ICPanelPainter oldDelegate) => false;
}

class _ICButtonPainter extends CustomPainter {
  const _ICButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 16) return;
    final path = _icOutline(size, 8);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF18496C), Color(0xFF0B233E)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.borderGold
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ICButtonPainter oldDelegate) => false;
}
