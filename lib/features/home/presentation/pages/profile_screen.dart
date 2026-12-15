import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../domain/entities/user_data_entity.dart';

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
painter: _HomeHexPainter(),
child: SafeArea(
child: LayoutBuilder(builder: (context, constraints) {
return Column(children: [
SizedBox(height: 54, child: Stack(children: [
Center(child: _ProfileHeading('USER PROFILE', royal: true)),
Positioned(right: 5, top: 2, child: GestureDetector(
behavior: HitTestBehavior.opaque,
onTap: () { playVibrateOnly(duration: 10); context.pop(); },
child: SizedBox(width: 50, height: 50,
child: Icon(Icons.home_outlined, size: 40, color: AppTheme.borderGold)),
)),
])),
Expanded(child: LayoutBuilder(builder: (context, body) {
return SingleChildScrollView(
padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
child: ConstrainedBox(
constraints: BoxConstraints(minHeight: math.max(0.0, body.maxHeight - 14)),
child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
CustomPaint(
painter: _HomeTilePainter(const Color(0xFF102D49), AppTheme.borderGold),
child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
child: Row(children: [
Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
Container(width: 50, height: 50,
decoration: BoxDecoration(shape: BoxShape.circle,
color: const Color(0xFF103451), border: Border.all(color: AppTheme.borderGold, width: 1.3)),
child: Icon(Icons.person_rounded, size: 32, color: AppTheme.borderGold)),
const SizedBox(width: 10),
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(userData.userName, style: GoogleFonts.rajdhani(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.borderGold)),
const SizedBox(height: 4),
Text('IBL ID : ${userData.userId.split('').take(6).join('').toUpperCase()}', style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
]),
]))),
const SizedBox(width: 12),
Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
const SizedBox(width: 36, height: 36, child: CustomPaint(painter: _ProfileCoinPainter())),
const SizedBox(width: 8),
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text('AVAILABLE COINS', style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
Text(userData.coinWon.toString(), style: GoogleFonts.robotoCondensed(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.borderGold)),
]),
]))),
const SizedBox(width: 12),
Expanded(child: Column(children: [
FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
FaIcon(loginIcon, color: AppTheme.borderGold, size: 12),
const SizedBox(width: 5),
Text(loginLabel, style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
])),
const SizedBox(height: 6),
_ProfileButton(title: 'LOG OUT', base: const Color(0xFF321D29), accent: AppTheme.borderGold,
onTap: () { playSoundFromList(4); showLogoutDialog(context); }),
])),
]),
),
),
const SizedBox(height: 10),
const _ProfileHeading('AUCTION INFO'),
const SizedBox(height: 10),
Row(spacing: 12, children: [
Expanded(child: _StatTile('AUCTION PLAYED', userData.gamePlayed.toString(), Icons.gavel_rounded, const Color(0xFF183B60), const Color(0xFF84BCE9))),
Expanded(child: _StatTile('QUALIFIED', userData.qualified.toString(), Icons.check_circle_outline, const Color(0xFF123B40), const Color(0xFF62C9BC))),
Expanded(child: _StatTile('DISQUALIFIED', userData.disqualified.toString(), Icons.cancel_outlined, const Color(0xFF40252E), const Color(0xFFE79A9A))),
]),
const SizedBox(height: 10),
const _ProfileHeading('ACHIEVEMENTS'),
const SizedBox(height: 10),
Row(spacing: 12, children: [
Expanded(child: _StatTile('FIRST PRIZE', userData.firstPrice.toString(), Icons.emoji_events_rounded, const Color(0xFF40321C), const Color(0xFFEAC45E), rank: '1')),
Expanded(child: _StatTile('SECOND PRIZE', userData.secondPrice.toString(), Icons.emoji_events_rounded, const Color(0xFF293746), const Color(0xFFC5D1E0), rank: '2')),
Expanded(child: _StatTile('THIRD PRIZE', userData.thirdPrice.toString(), Icons.emoji_events_rounded, const Color(0xFF30251E), const Color(0xFFCD956C), rank: '3')),
]),
]),
),
);
})),
]);
}),
),
),
),
);
}

void showLogoutDialog(BuildContext context) {
showDialog(context: context, barrierDismissible: true,
barrierColor: Colors.black.withValues(alpha: .7),
builder: (context) => const Dialog(backgroundColor: Colors.transparent,
insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
child: GoldenLogOutDialog()));
}
}

class _ProfileHeading extends StatelessWidget {
final String title;
final bool royal;
const _ProfileHeading(this.title, {this.royal = false});
@override
Widget build(BuildContext context) => SizedBox(width: royal ? 280 : 260, height: royal ? 38 : 28,
child: CustomPaint(painter: royal ? _InfoTitlePainter() : _HomeBannerPainter(),
child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
child: FittedBox(fit: BoxFit.scaleDown, child: Text(title,
style: royal ? GoogleFonts.cinzel(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.borderGold)
    : GoogleFonts.orbitron(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.borderGold, letterSpacing: 1)))))));
}

class _StatTile extends StatelessWidget {
final String title, value;
final IconData icon;
final Color base, accent;
final String? rank;
const _StatTile(this.title, this.value, this.icon, this.base, this.accent, {this.rank});
@override
Widget build(BuildContext context) => SizedBox(height: 66,
child: CustomPaint(painter: _HomeTilePainter(base, accent),
child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
SizedBox(width: 42, height: 42, child: Stack(alignment: Alignment.center, children: [
Icon(icon, size: 38, color: accent),
if (rank != null) Positioned(top: 10, child: Text(rank!, style: GoogleFonts.robotoCondensed(fontSize: 12, fontWeight: FontWeight.w900, color: base))),
])),
const SizedBox(width: 10),
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(title, style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
Text(value, style: GoogleFonts.robotoCondensed(fontSize: 22, fontWeight: FontWeight.w700, color: accent)),
]),
])))));
}

class _ProfileButton extends StatelessWidget {
final String title;
final Color base, accent;
final VoidCallback onTap;
const _ProfileButton({required this.title, required this.base, required this.accent, required this.onTap});
@override
Widget build(BuildContext context) => GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
child: SizedBox(width: 120, height: 34, child: CustomPaint(painter: _HomeTilePainter(base, accent),
child: Center(child: Text(title, style: GoogleFonts.rajdhani(fontSize: 15, fontWeight: FontWeight.w700, color: accent))))));
}

class GoldenLogOutDialog extends StatelessWidget {
const GoldenLogOutDialog({super.key});
@override
Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown,
child: SizedBox(width: 350, child: CustomPaint(painter: _ChampionshipInfoPainter(AppTheme.borderGold),
child: Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
child: Column(mainAxisSize: MainAxisSize.min, children: [
const _ProfileHeading('LOG OUT', royal: true),
const SizedBox(height: 12),
Text('ARE YOU SURE YOU WANT TO LOG OUT?', textAlign: TextAlign.center,
style: GoogleFonts.rajdhani(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
const SizedBox(height: 16),
Row(mainAxisAlignment: MainAxisAlignment.center, children: [
_ProfileButton(title: 'YES', base: const Color(0xFF123B40), accent: const Color(0xFF62C9BC), onTap: () {
context.read<UserAuthBloc>().add(SignOutRequested());
context.go('/login');
}),
const SizedBox(width: 20),
_ProfileButton(title: 'NO', base: const Color(0xFF40252E), accent: const Color(0xFFE79A9A), onTap: () => Navigator.pop(context)),
]),
])))));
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

class _HomeHexPainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final rect = Offset.zero & size;
canvas.drawRect(rect, Paint()..shader = const LinearGradient(
begin: Alignment.topLeft, end: Alignment.bottomRight,
colors: [Color(0xFF123451), Color(0xFF061225)],
).createShader(rect));
final paint = Paint()..color = const Color(0xFFBFA56A).withValues(alpha: .055)
..style = PaintingStyle.stroke..strokeWidth = .7;
const r = 24.0;
final dy = math.sqrt(3) * r;
for (int col = 0; col * r * 1.5 < size.width + r; col++) {
for (double y = -dy; y < size.height + dy; y += dy) {
final center = Offset(col * r * 1.5, y + (col.isOdd ? dy / 2 : 0));
final path = Path();
for (int i = 0; i < 6; i++) {
final a = i * math.pi / 3;
final x = center.dx + r * math.cos(a), yy = center.dy + r * math.sin(a);
if (i == 0) { path.moveTo(x, yy); } else { path.lineTo(x, yy); }
}
canvas.drawPath(path..close(), paint);
}
}
}
@override
bool shouldRepaint(covariant _HomeHexPainter oldDelegate) => false;
}

class _HomeBannerPainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final w = size.width, h = size.height;
final path = Path()..moveTo(24, 2)..lineTo(w-8, 2)..lineTo(w-24, h-2)..lineTo(8, h-2)..close();
canvas.drawPath(path, Paint()..color = const Color(0xFF103D60));
final p = Paint()..color = const Color(0xFFD9B76A)..style = PaintingStyle.stroke..strokeWidth = 1.5;
canvas.drawPath(path, p);
canvas.drawLine(const Offset(15, 2), Offset(0, h-2), p..strokeWidth = 2);
canvas.drawLine(Offset(w, 2), Offset(w-15, h-2), p);
}
@override
bool shouldRepaint(covariant _HomeBannerPainter oldDelegate) => false;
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

class _InfoTitlePainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final w = size.width, h = size.height;
final outer = Path()..moveTo(1,h/2)..lineTo(17,1)..lineTo(w-17,1)
..lineTo(w-1,h/2)..lineTo(w-17,h-1)..lineTo(17,h-1)..close();
canvas.drawPath(outer, Paint()..shader = const LinearGradient(
begin: Alignment.topCenter, end: Alignment.bottomCenter,
colors: [Color(0xFF19466B), Color(0xFF061C38)],
).createShader(Offset.zero & size));
canvas.drawPath(outer, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 1.5);
final inner = Path()..moveTo(8,h/2)..lineTo(21,5)..lineTo(w-21,5)
..lineTo(w-8,h/2)..lineTo(w-21,h-5)..lineTo(21,h-5)..close();
canvas.drawPath(inner, Paint()..color = AppTheme.borderGold..style = PaintingStyle.stroke..strokeWidth = 0.6);
for (final x in [25.0,w-25]) {
final y = h/2;
canvas.drawPath(Path()..moveTo(x,y-4)..lineTo(x+4,y)..lineTo(x,y+4)
..lineTo(x-4,y)..close(), Paint()..color = AppTheme.borderGold);
}
}
@override
bool shouldRepaint(covariant _InfoTitlePainter oldDelegate) => false;
}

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
Widget build(BuildContext context) {
final size = MediaQuery.of(context).size;

return SizedBox(
width: size.width * 0.28,
height: 70,
child: Row(
mainAxisAlignment: MainAxisAlignment.center,
spacing: 8,
children: [
Image.asset(image, width: 50, height: 50, fit: BoxFit.contain),
Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text(
title,
style: GoogleFonts.rajdhani(
color: Colors.white,
fontSize: 12,
fontWeight: FontWeight.bold,
),
),
Text(
value,
style: GoogleFonts.rajdhani(
color: AppTheme.borderGold,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
],
),
],
),
);
}
}
