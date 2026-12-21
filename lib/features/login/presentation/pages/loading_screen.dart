import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() =>
      _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  static const Color gold = Color(0xFFF4D58B);

  double _progress = 0.0;
  Timer? _timer;

  // ==========================================
  // FINALISED FRANCHISE ARRANGEMENT
  // ==========================================

  static const List<_Franchise> franchises = [
    // RIGHT SIDE

    // L1 - KKR
    _Franchise(
      'KKR',
      'KOLKATA\nKNIGHT ROCKERS',
      'kkr_logo.png',
      Color(0xFFA484F0),
    ),

    // L2 - LSG
    _Franchise(
      'LSG',
      'LUCKNOW\nSUPER GALLANTS',
      'lsg_logo.png',
      Color(0xFF59C8F4),
    ),

    // L3 - CSK (Centre)
    _Franchise(
      'CSK',
      'CHENNAI\nSUPREME KINGS',
      'csk_logo.png',
      Color(0xFFF6D13C),
    ),

    // L4 - GT
    _Franchise(
      'GT',
      'GUJARAT\nTHUNDERS',
      'gt_logo.png',
      Color(0xFF9AB5E4),
    ),

    // L5 - PK
    _Franchise(
      'PK',
      'PUNJAB\nKINETICS',
      'pk_logo.png',
      Color(0xFFF080B6),
    ),

    // LEFT SIDE

    // R1 - DC
    _Franchise(
      'DC',
      'DELHI\nCOMBATS',
      'dc_logo.png',
      Color(0xFF659DFF),
    ),

    // R2 - RR
    _Franchise(
      'RR',
      'RAJASTHAN\nRANGERS',
      'rr_logo.png',
      Color(0xFFA66DF5),
    ),

    // R3 - MI (Centre)
    _Franchise(
      'MI',
      'MUMBAI\nIGNITES',
      'mi_logo.png',
      Color(0xFF2789E8),
    ),

    // R4 - RCB
    _Franchise(
      'RCB',
      'ROYAL CHAMPIONS\nBENGALURU',
      'rcb_logo.png',
      Color(0xFFF34C53),
    ),

    // R5 - SRH
    _Franchise(
      'SRH',
      'STORMRISERS\nHYDERABAD',
      'srh_logo.png',
      Color(0xFFFF983B),
    ),
  ];

  // ==========================================
  // INITIALISATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startLoading();
      }
    });
  }

  // ==========================================
  // LOADING ANIMATION
  // ==========================================

  void _startLoading() {
    _timer = Timer.periodic(
      const Duration(milliseconds: 24),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_progress < 1.0) {
          setState(() {
            _progress = (_progress + 0.008)
                .clamp(0.0, 1.0)
                .toDouble();
          });
        } else {
          timer.cancel();
          context.go('/home');
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061225),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [Color(0xFF174268), Color(0xFF061225)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Y: fit the usable safe-area dimensions instead of forcing
              // every device into a single fixed 900 x 400 canvas.
              final compact = constraints.maxHeight < 360 ||
                  constraints.maxWidth < 680;
              final portrait = constraints.maxHeight > constraints.maxWidth;
              final gap = compact ? 6.0 : 12.0;
              final padding = compact ? 8.0 : 16.0;
              final minimumHeight = portrait ? 480.0 : 220.0;
              final needsScroll = constraints.maxHeight < minimumHeight;
              final height = math.max(
                constraints.maxHeight, minimumHeight,
              );

              final content = SizedBox(
                width: constraints.maxWidth,
                height: height,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: padding,
                    vertical: compact ? 6 : 12,
                  ),
                  child: portrait
                  // Rotation / narrow-window fallback. Preserve the
                  // mirrored groups and team order even here.
                      ? Column(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildCenterSection(),
                      ),
                      SizedBox(height: gap),
                      Expanded(
                        flex: 5,
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildFranchiseGroup(
                                franchises.sublist(5, 10),
                                reverse: false,
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: _buildFranchiseGroup(
                                franchises.sublist(0, 5),
                                reverse: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                      : Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildFranchiseGroup(
                          franchises.sublist(5, 10),
                          reverse: false,
                        ),
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        flex: 4,
                        child: _buildCenterSection(),
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        flex: 3,
                        child: _buildFranchiseGroup(
                          franchises.sublist(0, 5),
                          reverse: true,
                        ),
                      ),
                    ],
                  ),
                ),
              );

              return needsScroll
                  ? SingleChildScrollView(child: content)
                  : content;
            },
          ),
        ),
      ),
    );
  }

  // X: retain the same L4 asset, Russo One title, Cinzel slogan
  // and gold DL1 divider as the existing IBL brand.
  Widget _buildCenterSection() {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIBLLogo(),
              const SizedBox(height: 32),
              _buildLoadingSection(),
            ],
          ),
        ),
      ),
    );
  }

  // P8: both sides always have exactly five equal-height rows.
  Widget _buildFranchiseGroup(
      List<_Franchise> teams, {
        required bool reverse,
      }) {
    return Column(
      children: [
        for (final team in teams)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Keep the original 68-high F8 artwork and scale it
                // uniformly so its logo and combined name/acronym label stay aligned.
                if (constraints.maxWidth <= 0 ||
                    constraints.maxHeight <= 0) {
                  return const SizedBox.shrink();
                }
                final availableHeight =
                math.max(1.0, constraints.maxHeight - 10);
                final scale = math.min(
                  1.0,
                  math.min(
                    availableHeight / 68.0,
                    constraints.maxWidth / 180.0,
                  ),
                );
                final designWidth = (constraints.maxWidth / scale)
                    .clamp(180.0, 270.0)
                    .toDouble();

                return Center(
                  child: SizedBox(
                    width: constraints.maxWidth,
                    height: availableHeight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: designWidth,
                        height: 68,
                        child: _buildFranchise(team, reverse: reverse),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildFranchise(_Franchise team, {required bool reverse}) {
    final labelStyle = GoogleFonts.russoOne(
      color: Colors.white,
      fontSize: 12,
      height: 1.15,
    );

    String caption(_Franchise item, bool mirrored) => mirrored
        ? '${item.acronym} - ${item.fullName}'
        : '${item.fullName} - ${item.acronym}';

    return SizedBox(
      width: double.infinity,
      height: 68,
      child: Stack(children: [
        Positioned(
          top: 15, bottom: 15,
          left: reverse ? 0 : 59,
          right: reverse ? 59 : 0,
          child: CustomPaint(
            painter: _FranchiseExtensionPainter(team.color, reverse),
            child: Padding(
              padding: EdgeInsets.fromLTRB(reverse ? 14 : 8, 3, reverse ? 8 : 14, 3),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  // X + Y: all franchise captions share the natural
                  // reference dimensions of the longest two-line caption.
                  // Hidden references occupy space but never paint or
                  // expose duplicate semantics. No label is clipped to a
                  // guessed text width.
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      for (int i = 0; i < franchises.length; i++)
                        Visibility(
                          visible: franchises[i].acronym == team.acronym,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Text(
                            caption(
                              franchises[i],
                              franchises[i].acronym == team.acronym
                                  ? reverse
                                  : i < 5,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            style: labelStyle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          left: reverse ? null : 0,
          right: reverse ? 0 : null,
          child: SizedBox(
            width: 60,
            child: CustomPaint(
              painter: _F8ContainerPainter(team.color, reverse),
              child: Center(
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Image.asset(
                    'assets/images/png/${team.image}',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildIBLLogo() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/images/png/ibl_logo_l4.png', width: 160, height: 160,
          fit: BoxFit.contain, filterQuality: FilterQuality.high),
      const SizedBox(height: 12),
      FittedBox(fit: BoxFit.scaleDown, child: Text('INDIAN BIDDING LEAGUE',
          maxLines: 1, softWrap: false, textAlign: TextAlign.center,
          style: GoogleFonts.russoOne(color: gold, fontSize: 23, letterSpacing: 0.6,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 5, offset: Offset(0, 2))]))),
      const SizedBox(height: 10),
      const SizedBox(width: 250, height: 10, child: CustomPaint(painter: _DL1DividerPainter())),
      const SizedBox(height: 10),
      FittedBox(fit: BoxFit.scaleDown, child: Text('OWN YOUR DREAM TEAM',
          maxLines: 1, softWrap: false, textAlign: TextAlign.center,
          style: GoogleFonts.cinzel(color: gold, fontSize: 16, letterSpacing: 2,
              fontWeight: FontWeight.w700))),
    ]);
  }

  Widget _buildLoadingSection() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 220, height: 10,
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(color: const Color(0xFF102D49),
            border: Border.all(color: gold)),
        child: Align(alignment: Alignment.centerLeft,
            child: FractionallySizedBox(widthFactor: _progress, heightFactor: 1,
                child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF0BC),
                    Color(0xFFDDB44F),
                    Color(0xFFC99B40),
                  ],
                ))))),
      ),
      const SizedBox(height: 12),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 30,
              height: 12,
              child: CustomPaint(
                painter: _LoadingCaptionFlourishPainter(),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'CONNECTING TO THE ARENA',
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: GoogleFonts.oxanium(
                color: gold,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 6),
            const SizedBox(
              width: 30,
              height: 12,
              child: CustomPaint(
                painter: _LoadingCaptionFlourishPainter(mirror: true),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

class _Franchise {
  final String acronym;
  final String fullName;
  final String image;
  final Color color;
  const _Franchise(this.acronym, this.fullName, this.image, this.color);
}

// F8: clipped opposite corners and mirrored 3px accents.
class _F8ContainerPainter extends CustomPainter {
  final Color color;
  final bool reverse;
  const _F8ContainerPainter(this.color, this.reverse);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (reverse) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    const inset = 1.5;
    const cut = 12.0;
    final w = size.width - inset;
    final h = size.height - inset;
    final path = Path()
      ..moveTo(inset + cut, inset)
      ..lineTo(w, inset)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(inset, h)
      ..lineTo(inset, inset + cut)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF082F5D));
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 1.5..strokeJoin = StrokeJoin.round);
    final accent = Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 3..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..moveTo(inset, inset + cut + 4)
      ..lineTo(inset, inset + cut)..lineTo(inset + cut, inset)
      ..lineTo(inset + cut + 12, inset), accent);
    canvas.drawPath(Path()..moveTo(w, h - cut - 4)
      ..lineTo(w, h - cut)..lineTo(w - cut, h)
      ..lineTo(w - cut - 12, h), accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _F8ContainerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.reverse != reverse;
}

class _FranchiseExtensionPainter extends CustomPainter {
  final Color color;
  final bool reverse;
  const _FranchiseExtensionPainter(this.color, this.reverse);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (reverse) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final w = size.width;
    final h = size.height;
    final path = Path()..moveTo(0.8, 0.8)..lineTo(w - 12, 0.8)
      ..lineTo(w - 0.8, h / 2)..lineTo(w - 12, h - 0.8)
      ..lineTo(0.8, h - 0.8)..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF102D49));
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 1.4..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _FranchiseExtensionPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.reverse != reverse;
}

class _DL1DividerPainter extends CustomPainter {
  const _DL1DividerPainter();
  @override
  void paint(Canvas canvas, Size size) {
    const gold = Color(0xFFF4D58B);
    final x = size.width / 2;
    final y = size.height / 2;
    final left = Paint()..strokeWidth = 1.2..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(colors: [Color(0x00F4D58B), gold])
          .createShader(Rect.fromLTRB(0, 0, x - 24, size.height));
    final right = Paint()..strokeWidth = 1.2..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(colors: [gold, Color(0x00F4D58B)])
          .createShader(Rect.fromLTRB(x + 24, 0, size.width, size.height));
    canvas.drawLine(Offset(0, y), Offset(x - 24, y), left);
    canvas.drawLine(Offset(x + 24, y), Offset(size.width, y), right);
    for (final dx in [-14.0, 0.0, 14.0]) {
      final r = dx == 0 ? 5.0 : 2.5;
      final cx = x + dx;
      canvas.drawPath(Path()..moveTo(cx, y - r)..lineTo(cx + r, y)
        ..lineTo(cx, y + r)..lineTo(cx - r, y)..close(), Paint()..color = gold);
    }
  }
  @override
  bool shouldRepaint(covariant _DL1DividerPainter oldDelegate) => false;
}


// Symmetrical gold line-and-diamond ornaments for the loading caption.
class _LoadingCaptionFlourishPainter extends CustomPainter {
  final bool mirror;
  const _LoadingCaptionFlourishPainter({this.mirror = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const gold = Color(0xFFF4D58B);

    canvas.save();
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final y = size.height / 2;
    final diamondX = size.width - 4;
    final radius = size.height * .28;
    final lineEnd = diamondX - radius - 2;

    final line = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00F4D58B), gold],
      ).createShader(Rect.fromLTWH(0, 0, lineEnd, size.height))
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, y), Offset(lineEnd, y), line);

    final diamond = Path()
      ..moveTo(diamondX, y - radius)
      ..lineTo(diamondX + radius, y)
      ..lineTo(diamondX, y + radius)
      ..lineTo(diamondX - radius, y)
      ..close();
    canvas.drawPath(diamond, Paint()..color = gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LoadingCaptionFlourishPainter oldDelegate) =>
      oldDelegate.mirror != mirror;
}
