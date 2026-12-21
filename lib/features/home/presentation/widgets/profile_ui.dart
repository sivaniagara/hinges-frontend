import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/presentation/widgets/w_header.dart';

const profileNavy = Color(0xFF07182D);
const profilePanelBlue = Color(0xFF102D49);

// Z: exact gradient from the old profile's _HomeHexPainter, with no pattern.
const profileBackground = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF123451), Color(0xFF061225)],
);

TextStyle profileBody({
  double size = 13,
  Color color = Colors.white,
  FontWeight weight = FontWeight.w600,
}) =>
    GoogleFonts.robotoCondensed(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );

TextStyle profileHeading({double size = 16, Color color = AppTheme.borderGold}) =>
    GoogleFonts.cinzel(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w800,
    );

/// Original _HomeTilePainter shape, palette and inset corner decoration.
class ProfilePanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color accent;
  final bool cornerAccents;

  const ProfilePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.color = profilePanelBlue,
    this.accent = AppTheme.borderGold,
    this.cornerAccents = true,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _PanelPainter(color, accent, cornerAccents),
        child: Padding(padding: padding, child: child),
      );
}

class _PanelPainter extends CustomPainter {
  final Color fill, accent;
  final bool cornerAccents;
  const _PanelPainter(this.fill, this.accent, this.cornerAccents);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 8) return;
    final w = size.width, h = size.height;
    final cut = (size.shortestSide * .24).clamp(2.0, 10.0).toDouble();
    final path = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();
    canvas.drawPath(path, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [fill, Color.lerp(fill, profileNavy, .45)!],
      ).createShader(Offset.zero & size));
    final border = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(path, border);
    if (cornerAccents && size.shortestSide >= 34) {
      // Preserve the original two inset corner accents, bounded for small tiles.
      final reach = (size.shortestSide * .36).clamp(14.0, 29.0).toDouble();
      final elbow = (reach * .48).clamp(8.0, 13.0).toDouble();
      final corners = Path()
        ..moveTo(6, reach)
        ..lineTo(6, elbow)
        ..lineTo(elbow, 6)
        ..lineTo(reach, 6)
        ..moveTo(w - reach, h - 6)
        ..lineTo(w - elbow, h - 6)
        ..lineTo(w - 6, h - elbow)
        ..lineTo(w - 6, h - reach);
      canvas.drawPath(corners, border..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant _PanelPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.accent != accent ||
      oldDelegate.cornerAccents != cornerAccents;
}

/// A compact visible button with at least 44px vertical touch area.
/// Callers own V feedback, once per valid tap.
class ProfileActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color background;
  final Color accent;
  const ProfileActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = const Color(0xFF082F5D),
    this.accent = AppTheme.borderGold,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: ProfilePanel(
                color: background,
                accent: accent,
                cornerAccents: false,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: profileBody(size: 13, color: accent, weight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      );
}

class ProfileIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double iconSize;
  const ProfileIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        iconSize: iconSize,
        color: AppTheme.borderGold,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 50, height: 50),
        icon: Icon(icon),
      );
}

/// Symmetric reserves prevent the title from colliding with the navigation icon.
class ProfileHeaderRow extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const ProfileHeaderRow({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 50, height: 50),
          const SizedBox(width: 4),
          Expanded(child: Align(alignment: Alignment.topCenter, child: WHeader(title: title))),
          const SizedBox(width: 4),
          SizedBox(width: 50, height: 50, child: trailing),
        ],
      );
}

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 10, thickness: .7, color: AppTheme.borderGold);
}

/// A single bounded design canvas. Its natural height includes all content;
/// the parent provides the real viewport constraints. No scroll or clipping.
/// Prefer smaller natural layouts first; proportional fitting is the fallback
/// for unusually short/narrow screens and larger system text.
class ProfileFitBox extends StatelessWidget {
  final double width;
  final Widget child;
  final Alignment alignment;
  const ProfileFitBox({
    super.key,
    required this.width,
    required this.child,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(width: width, child: child),
      );
}

/// The same custom IBL metallic coin used by the profile, no dollar icon.
class ProfileCoinIcon extends StatelessWidget {
  final double size;
  const ProfileCoinIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _ProfileCoinPainter()),
      );
}

class _ProfileCoinPainter extends CustomPainter {
  const _ProfileCoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    if (r <= 0) return;
    canvas.drawCircle(center, r, Paint()
      ..shader = const LinearGradient(colors: [
        Color(0xFFFFE7A3), Color(0xFFD6A63F), Color(0xFF9A6B20),
      ]).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r, Paint()
      ..color = const Color(0xFFF8D988)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);
    canvas.drawCircle(center, r * .76, Paint()
      ..color = const Color(0xFF936A24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8);
    final text = TextPainter(
      text: TextSpan(
        text: 'IBL',
        style: GoogleFonts.robotoCondensed(
          fontSize: size.width * .31,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF72501B),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(covariant _ProfileCoinPainter oldDelegate) => false;
}

