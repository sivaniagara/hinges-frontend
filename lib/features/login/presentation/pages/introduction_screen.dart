import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class IntroductionScreen extends StatefulWidget {
  const IntroductionScreen({super.key});

  @override
  State<IntroductionScreen> createState() =>
      _IntroductionScreenState();
}

class _IntroductionScreenState extends State<IntroductionScreen> {
  static const Color gold = Color(0xFFF4D58B);

  double _progress = 0.0;
  Timer? _timer;

  // ==========================================
  // FINALISED FRANCHISE ARRANGEMENT
  // ==========================================

  static const List<_Franchise> franchises = [
    // LEFT SIDE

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

    // RIGHT SIDE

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
          context.go('/login');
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Plain sapphire background — no scattered artwork.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [Color(0xFF174268), Color(0xFF061225)],
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 900,
                  height: 400,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(flex: 4, child: _buildFranchiseGroup(franchises.sublist(5, 10), reverse: false)),
                        Expanded(flex: 3, child: Column(
                          children: [
                            Expanded(child: Center(child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(width: 230, child: _buildIBLLogo()),
                            ))),
                            const SizedBox(height: 8),
                            FittedBox(fit: BoxFit.scaleDown, child: _buildLoadingSection()),
                            const SizedBox(height: 8),
                          ],
                        )),
                        Expanded(flex: 4, child: _buildFranchiseGroup(franchises.sublist(0, 5), reverse: true)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // P7 - MIRRORED VERTICAL LINEUP
  // ==========================================

  Widget _buildFranchiseGroup(List<_Franchise> teams, {required bool reverse}) {
    return Column(
      children: [
        for (final team in teams)
          Expanded(child: _buildFranchise(team, reverse: reverse)),
      ],
    );
  }

  Widget _buildFranchise(_Franchise team, {required bool reverse}) {
    final logo = Image.asset('assets/images/png/${team.image}',
        width: 60, height: 60, fit: BoxFit.contain,
        filterQuality: FilterQuality.high);
    final details = Expanded(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: reverse ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        SizedBox(width: 84, height: 22, child: CustomPaint(
          painter: _RoyalRibbonPainter(team.color),
          child: Center(child: Text(team.acronym, style: GoogleFonts.barlowCondensed(
            color: team.color, fontSize: 17, height: 1, fontWeight: FontWeight.w900,
          ))),
        )),
        const SizedBox(height: 3),
        FittedBox(fit: BoxFit.scaleDown, child: Text(team.fullName,
            textAlign: reverse ? TextAlign.right : TextAlign.left,
            maxLines: 2, style: GoogleFonts.russoOne(color: Colors.white, fontSize: 11, height: 1.1))),
      ],
    ));
    return Row(children: reverse
        ? [details, const SizedBox(width: 10), logo]
        : [logo, const SizedBox(width: 10), details]);
  }

  // ==========================================
  // CENTRAL IBL LOGO
  // ==========================================

  Widget _buildIBLLogo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // IBL LOGO
        Image.asset(
          'assets/images/png/ibl_logo_l4.png',
          width: 160,
          height: 160,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),

        const SizedBox(height: 12),

        // MAIN HEADING
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'INDIAN BIDDING LEAGUE',
              maxLines: 1,
              style: GoogleFonts.russoOne(
                color: gold,
                fontSize: 23,
                shadows: const [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 6),

        // SUBTITLE
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'OWN YOUR DREAM TEAM',
              maxLines: 1,
              style: GoogleFonts.barlowCondensed(
                color: gold,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // LOADING SECTION
  // ==========================================

  Widget _buildLoadingSection() {
    return SizedBox(width: 230, child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 44, height: 44, child: CustomPaint(painter: _HammerLoaderPainter(_progress))),
        const SizedBox(height: 3),
        Text('${(_progress * 100).round()}%', style: GoogleFonts.robotoMono(
            color: gold, fontSize: 14, height: 1.1, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, child: Text('LOADING...',
            style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 15,
                fontWeight: FontWeight.w700, letterSpacing: 1))),
      ],
    ));
  }
}

class _HammerLoaderPainter extends CustomPainter {
  final double progress;
  const _HammerLoaderPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 88);
    const center = Offset.zero;
    canvas.drawCircle(center, 40, Paint()..color = const Color(0xFF102D49));
    final ring = Paint()..style = PaintingStyle.stroke..strokeWidth = 6
      ..strokeCap = StrokeCap.round..color = const Color(0xFF294561);
    canvas.drawCircle(center, 40, ring);
    ring.color = const Color(0xFFF4D58B);
    if (progress > 0) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: 40), -math.pi / 2,
          2 * math.pi * progress, false, ring);
    }
    final dots = Paint()..color = const Color(0x80BFA56A);
    for (var i = 0; i < 48; i++) {
      final angle = i * 2 * math.pi / 48;
      canvas.drawCircle(Offset(33 * math.cos(angle), 33 * math.sin(angle)), .8, dots);
    }
    canvas.rotate(-math.pi / 4);
    canvas.scale(0.80); // Approx. 18 px hammer on the 44 px canvas.
    final hammer = Paint()..shader = const LinearGradient(colors: [
      Color(0xFFFFF0BC), Color(0xFFDDB44F), Color(0xFF977025)
    ]).createShader(const Rect.fromLTWH(-22, -24, 44, 48));
    for (final rect in [const Rect.fromLTWH(-4, -8, 8, 32),
      const Rect.fromLTWH(-17, -21, 34, 16),
      const Rect.fromLTWH(-21, -24, 8, 22),
      const Rect.fromLTWH(13, -24, 8, 22)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), hammer);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _HammerLoaderPainter oldDelegate) => oldDelegate.progress != progress;
}

// ==========================================
// FRANCHISE DATA MODEL
// ==========================================

class _Franchise {
  final String acronym;
  final String fullName;
  final String image;
  final Color color;

  const _Franchise(
      this.acronym,
      this.fullName,
      this.image,
      this.color,
      );
}

// ==========================================
// F3 - ROYAL RIBBON PAINTER
// ==========================================
class _RoyalRibbonPainter extends CustomPainter {
  final Color color;
  const _RoyalRibbonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(1.5, 1.5)
      ..lineTo(w - 1.5, 1.5)
      ..lineTo(w - 9, h / 2)
      ..lineTo(w - 1.5, h - 1.5)
      ..lineTo(1.5, h - 1.5)
      ..lineTo(9, h / 2)
      ..close();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawPath(path, Paint()..color = const Color(0xFF19466B));
    canvas.drawPath(path, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RoyalRibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}
