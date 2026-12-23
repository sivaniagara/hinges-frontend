import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/presentation/widgets/w_header.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../domain/entities/user_data_entity.dart';

// Old live Profile + PF4 + Royal Circuit + A.
// Z (PS2/rank progression) is deliberately inactive.
// No changes to user entity, account routes, authentication or server API.

TextStyle _profileText({
  double size = 12,
  Color color = Colors.white,
  FontWeight weight = FontWeight.w700,
}) =>
    GoogleFonts.robotoCondensed(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );

TextStyle _profileTitle({double size = 16}) => GoogleFonts.cinzel(
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: AppTheme.borderGold,
);

class ProfileScreen extends StatelessWidget {
  final UserDataEntity userData;
  const ProfileScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<UserAuthBloc>().state;
    final String loginLabel;
    final FaIconData loginIcon;

    if (authState is GoogleAuthenticated) {
      loginLabel = 'LOGGED IN WITH GOOGLE';
      loginIcon = FontAwesomeIcons.google;
    } else if (authState is GuestAuthenticated) {
      loginLabel = 'LOGGED IN AS GUEST';
      loginIcon = FontAwesomeIcons.user;
    } else if (authState is FacebookAuthenticated) {
      loginLabel = 'LOGGED IN WITH FACEBOOK';
      loginIcon = FontAwesomeIcons.facebook;
    } else if (authState is EmailAuthenticated) {
      loginLabel = 'LOGGED IN WITH EMAIL';
      loginIcon = FontAwesomeIcons.envelope;
    } else {
      loginLabel = 'LOGIN METHOD UNAVAILABLE';
      loginIcon = FontAwesomeIcons.user;
    }

    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Scaffold(
        backgroundColor: const Color(0xFF07182D),
        body: CustomPaint(
          painter: _GoldenCircuitPainter(),
          child: SafeArea(
            child: Column(
              children: [
                // I: 4px top + (50 - 34) / 2 = 12px header gap.
                // The bottom 4px keeps the original total header height.
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // F: symmetric reservations keep the header centered.
                      final side = (constraints.maxWidth * .22)
                          .clamp(0.0, 50.0).toDouble();
                      final diameter = side.clamp(0.0, 42.0).toDouble();
                      final glyphSize = diameter * 32 / 42;
                      return SizedBox(
                        height: 50,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(width: side, height: 50),
                            const SizedBox(width: 4),
                            const Expanded(
                              child: Center(
                                child: WHeader(title: 'USER PROFILE', height: 34),
                              ),
                            ),
                            const SizedBox(width: 4),
                            SizedBox(
                              width: side,
                              height: 50,
                              child: IconButton(
                                tooltip: 'Home',
                                padding: EdgeInsets.zero,
                                iconSize: diameter,
                                color: AppTheme.borderGold,
                                // O: transparent 42px circle with a 32px Home
                                // glyph, within the original navigation target.
                                icon: SizedBox.square(
                                  dimension: diameter,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.borderGold,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.home_outlined,
                                        size: glyphSize,
                                        color: AppTheme.borderGold,
                                      ),
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  playCommonButtonFeedback(
                                      CommonButtonFeedback.navigation);
                                  context.pop();
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                    child: LayoutBuilder(
                      builder: (context, viewport) {
                        if (viewport.maxWidth <= 0 ||
                            viewport.maxHeight <= 0) {
                          return const SizedBox.shrink();
                        }
                        final wide =
                            viewport.maxWidth >= viewport.maxHeight * 1.15;
                        final designWidth = wide
                            ? viewport.maxWidth.clamp(620.0, 1000.0).toDouble()
                            : viewport.maxWidth.clamp(300.0, 450.0).toDouble();

                        // F: scale the entire natural-height body inside its
                        // actual remaining viewport. No scrolling or clipping.
                        return SizedBox.expand(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: designWidth,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _AccountCard(
                                    data: userData,
                                    loginLabel: loginLabel,
                                    loginIcon: loginIcon,
                                    wide: wide,
                                    onLogout: () {
                                      playCommonButtonFeedback(
                                          CommonButtonFeedback.selection);
                                      showLogoutDialog(context);
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  const WHeader(
                                    title: 'AUCTION INFO',
                                    width: 260,
                                    height: 28,
                                  ),
                                  const SizedBox(height: 6),
                                  _TileRow(
                                    tiles: [
                                      _StatTile(
                                        'AUCTIONS PLAYED',
                                        userData.gamePlayed.toString(),
                                        Icons.gavel_rounded,
                                        const Color(0xFF183B60),
                                        const Color(0xFF84BCE9),
                                        compact: !wide,
                                      ),
                                      _StatTile(
                                        'QUALIFIED',
                                        userData.qualified.toString(),
                                        Icons.check_circle_outline,
                                        const Color(0xFF123B40),
                                        const Color(0xFF62C9BC),
                                        compact: !wide,
                                      ),
                                      _StatTile(
                                        'DISQUALIFIED',
                                        userData.disqualified.toString(),
                                        Icons.cancel_outlined,
                                        const Color(0xFF40252E),
                                        const Color(0xFFE79A9A),
                                        compact: !wide,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const WHeader(
                                    title: 'ACHIEVEMENTS',
                                    width: 260,
                                    height: 28,
                                  ),
                                  const SizedBox(height: 6),
                                  _TileRow(
                                    tiles: [
                                      _StatTile(
                                        'FIRST PRIZE',
                                        userData.firstPrice.toString(),
                                        Icons.emoji_events_rounded,
                                        const Color(0xFF40321C),
                                        const Color(0xFFEAC45E),
                                        rank: '1',
                                        compact: !wide,
                                      ),
                                      _StatTile(
                                        'SECOND PRIZE',
                                        userData.secondPrice.toString(),
                                        Icons.emoji_events_rounded,
                                        const Color(0xFF293746),
                                        const Color(0xFFC5D1E0),
                                        rank: '2',
                                        compact: !wide,
                                      ),
                                      _StatTile(
                                        'THIRD PRIZE',
                                        userData.thirdPrice.toString(),
                                        Icons.emoji_events_rounded,
                                        const Color(0xFF30251E),
                                        const Color(0xFFCD956C),
                                        rank: '3',
                                        compact: !wide,
                                      ),
                                    ],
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showLogoutDialog(BuildContext context) {
    final authBloc = context.read<UserAuthBloc>();
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: .7),
      builder: (_) => BlocProvider.value(
        value: authBloc,
        child: const Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: GoldenLogOutDialog(),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final UserDataEntity data;
  final String loginLabel;
  final FaIconData loginIcon;
  final bool wide;
  final VoidCallback onLogout;

  const _AccountCard({
    required this.data,
    required this.loginLabel,
    required this.loginIcon,
    required this.wide,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final identity = Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF103451),
            border: Border.all(color: AppTheme.borderGold, width: 1.3),
          ),
          child: const Icon(Icons.person_rounded,
              color: AppTheme.borderGold, size: 32),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.userName, style: _profileTitle(), softWrap: true),
              const SizedBox(height: 4),
              Text(
                "IBL ID: ${data.userId.split('').take(6).join('').toUpperCase()}",
                style: _profileText(),
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    );

    final balance = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 36,
            height: 36,
            child: CustomPaint(painter: _ProfileCoinPainter()),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AVAILABLE COINS', style: _profileText()),
              Text(data.coinWon.toString(),
                  style: _profileText(size: 22, color: AppTheme.borderGold)),
            ],
          ),
        ],
      ),
    );

    final session = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(loginIcon, color: AppTheme.borderGold, size: 12),
              const SizedBox(width: 5),
              Text(loginLabel, style: _profileText()),
            ],
          ),
        ),
        const SizedBox(height: 2),
        _ProfileButton(
          title: 'LOG OUT',
          base: const Color(0xFF321D29),
          accent: AppTheme.borderGold,
          onTap: onLogout,
        ),
      ],
    );

    return CustomPaint(
      painter: _HomeTilePainter(
          const Color(0xFF102D49), AppTheme.borderGold),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: wide
            ? Row(
          children: [
            Expanded(child: identity),
            const SizedBox(width: 12),
            Expanded(child: balance),
            const SizedBox(width: 12),
            Expanded(child: session),
          ],
        )
            : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            identity,
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: balance),
                const SizedBox(width: 8),
                Expanded(child: session),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TileRow extends StatelessWidget {
  final List<Widget> tiles;
  const _TileRow({required this.tiles});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < tiles.length; i++) ...[
        if (i != 0) const SizedBox(width: 12),
        Expanded(child: tiles[i]),
      ],
    ],
  );
}

class _StatTile extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color base, accent;
  final String? rank;
  final bool compact;

  const _StatTile(
      this.title, this.value, this.icon, this.base, this.accent, {
        this.rank,
        required this.compact,
      });

  @override
  Widget build(BuildContext context) {
    final symbol = SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: 38, color: accent),
          if (rank case final String number)
            Positioned(
              top: 10,
              child: SizedBox(
                width: 16,
                height: 15,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(number, style: _profileText(
                    size: 12, color: base, weight: FontWeight.w900,
                  )),
                ),
              ),
            ),
        ],
      ),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
      compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(title, style: _profileText(), textAlign: TextAlign.center),
        Text(value, style: _profileText(size: 22, color: accent)),
      ],
    );
    return SizedBox(
      height: compact ? 84 : 66,
      child: CustomPaint(
        painter: _HomeTilePainter(base, accent),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: compact
                ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [symbol, details],
            )
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                symbol,
                const SizedBox(width: 10),
                details,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  final String title;
  final Color base, accent;
  final VoidCallback onTap;

  const _ProfileButton({
    required this.title,
    required this.base,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        height: 44,
        child: Center(
          child: SizedBox(
            width: 120,
            height: 34,
            child: CustomPaint(
              painter: _HomeTilePainter(base, accent),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      style: _profileText(size: 15, color: accent),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// Same public dialog class, same sign-out event and route.
class GoldenLogOutDialog extends StatelessWidget {
  const GoldenLogOutDialog({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ChampionshipInfoPainter(AppTheme.borderGold),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 314,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const WHeader(title: 'LOG OUT', width: 280),
              const SizedBox(height: 12),
              Text(
                'ARE YOU SURE YOU WANT TO LOG OUT?',
                textAlign: TextAlign.center,
                style: _profileText(size: 14),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ProfileButton(
                    title: 'YES',
                    base: const Color(0xFF123B40),
                    accent: const Color(0xFF62C9BC),
                    onTap: () {
                      playCommonButtonFeedback(
                          CommonButtonFeedback.confirmation);
                      final authBloc = context.read<UserAuthBloc>();
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      authBloc.add(SignOutRequested());
                      router.go('/login');
                    },
                  ),
                  const SizedBox(width: 20),
                  _ProfileButton(
                    title: 'NO',
                    base: const Color(0xFF40252E),
                    accent: const Color(0xFFE79A9A),
                    onTap: () {
                      playCommonButtonFeedback(
                          CommonButtonFeedback.navigation);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ProfileCoinPainter extends CustomPainter {
  const _ProfileCoinPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    canvas.drawCircle(center, r, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE7A3), Color(0xFFD6A63F), Color(0xFF9A6B20)]).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r, Paint()..color = const Color(0xFFF8D988)..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawCircle(center, r * .76, Paint()..color = const Color(0xFF936A24)..style = PaintingStyle.stroke..strokeWidth = .8);
    final text = TextPainter(text: TextSpan(text: 'IBL', style: GoogleFonts.robotoCondensed(fontSize: size.width * .31, fontWeight: FontWeight.w900, color: const Color(0xFF72501B))), textDirection: TextDirection.ltr)..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
  @override
  bool shouldRepaint(covariant _ProfileCoinPainter oldDelegate) => false;
}

// H6 — Golden Circuit: static, asset-free background.
class _GoldenCircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF143551), Color(0xFF040E20)],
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
        end: Alignment.bottomRight, colors: [base, Color.lerp(base, const Color(0xFF07182D), .45)!])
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

class _ChampionshipInfoPainter extends CustomPainter {
  final Color accent;
  _ChampionshipInfoPainter(this.accent);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const cut = 14.0;
    final path = Path()..moveTo(cut, 1)..lineTo(w-cut, 1)..lineTo(w-1, cut)
      ..lineTo(w-1, h-cut)..lineTo(w-cut, h-1)..lineTo(cut, h-1)
      ..lineTo(1, h-cut)..lineTo(1, cut)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [const Color(0xFF07182D).withValues(alpha: 0.88),
        const Color(0xFF07182D).withValues(alpha: 0.72)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [accent.withValues(alpha: 0.12), accent.withValues(alpha: 0.015)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2);
    final corners = Path()
      ..moveTo(6,35)..lineTo(6,17)..lineTo(17,6)..lineTo(35,6)
      ..moveTo(w-35,6)..lineTo(w-17,6)..lineTo(w-6,17)..lineTo(w-6,35)
      ..moveTo(6,h-35)..lineTo(6,h-17)..lineTo(17,h-6)..lineTo(35,h-6)
      ..moveTo(w-35,h-6)..lineTo(w-17,h-6)..lineTo(w-6,h-17)..lineTo(w-6,h-35);
    canvas.drawPath(corners, Paint()..color = accent..style = PaintingStyle.stroke
      ..strokeWidth = 2.2..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant _ChampionshipInfoPainter oldDelegate) => oldDelegate.accent != accent;
}

// Public legacy widget retained to preserve any existing imports.
class GoldenChamberCard extends StatelessWidget {
  final String image;
  final String title;
  final String value;
  final Color color;

  const GoldenChamberCard({
    super.key,
    required this.image,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width * .28,
    height: 70,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(image, width: 50, height: 50, fit: BoxFit.contain),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: _profileText()),
              Text(value,
                  style: _profileText(size: 18, color: AppTheme.borderGold)),
            ],
          ),
        ],
      ),
    ),
  );
}
