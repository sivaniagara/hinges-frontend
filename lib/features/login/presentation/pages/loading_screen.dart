import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/app_images.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _teamsController;

  late Animation<double> _fade;
  late Animation<double> _scale;

  double _progress = 0.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    /// Drives the "teams fly in from outside" entrance — each row reads
    /// its own slice of this single controller (see _TeamRow) so the
    /// whole roster staggers in one-by-one instead of popping at once.
    _teamsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fade = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _scale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _fadeController.forward();
      _teamsController.forward();
      _startLoading();
    });
  }

  void _startLoading() {
    _timer = Timer.periodic(const Duration(milliseconds: 8), (timer) {
      if (_progress < 1.0) {
        if (!mounted) { timer.cancel(); return; }
        setState(() => _progress = (_progress + 0.008).clamp(0.0, 1.0).toDouble());
      } else {
        _timer?.cancel();
        if (mounted) context.go('/home');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    _pulseController.dispose();
    _teamsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomPaint(
        painter: const _ChampionshipHexagonPainter(),
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 760,
                  height: 340,
                  child: Row(children: [
                    const SizedBox(width: 12),
                    SizedBox(width: 198, child: _TeamColumn(
                      teams: _leftTeams, pulseController: _pulseController,
                      entranceController: _teamsController, alignRight: false,
                    )),
                    Expanded(child: FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(scale: _scale, child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/png/ibl_logo_l4.png', width: 180, height: 170, fit: BoxFit.contain),
                          const SizedBox(height: 10),
                          Text('INDIAN BIDDING LEAGUE', style: GoogleFonts.cinzel(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFFF4D58B))),
                          const SizedBox(height: 18),
                          _buildGoldenProgressBar(),
                          const SizedBox(height: 8),
                          Text('${(_progress * 100).round()}%', style: GoogleFonts.robotoCondensed(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFF4D58B))),
                          const SizedBox(height: 6),
                          Text('CONNECTING TO THE ARENA...', style: GoogleFonts.rajdhani(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      )),
                    )),
                    SizedBox(width: 198, child: _TeamColumn(
                      teams: _rightTeams, pulseController: _pulseController,
                      entranceController: _teamsController, alignRight: true,
                    )),
                    const SizedBox(width: 12),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  /// Team data — logo asset + two-line display name
  static final List<_TeamData> _leftTeams = [
    _TeamData(AppImages.miLogo, 'MUMBAI', 'IGNITES'),
    _TeamData(AppImages.cskLogo, 'CHENNAI', 'SUPREME KINGS'),
    _TeamData(AppImages.kkrLogo, 'KOLKATA', 'KNIGHT ROCKERS'),
    _TeamData(AppImages.rcbLogo, 'ROYAL CHAMPIONS', 'BENGALURU'),
    _TeamData(AppImages.pkLogo, 'PUNJAB', 'KINETICS'),
  ];

  static final List<_TeamData> _rightTeams = [
    _TeamData(AppImages.srhLogo, 'STORMRISERS', 'HYDERABAD'),
    _TeamData(AppImages.rrLogo, 'RAJASTHAN', 'RANGERS'),
    _TeamData(AppImages.gtLogo, 'GUJARAT', 'THUNDERS'),
    _TeamData(AppImages.lsgLogo, 'LUCKNOW', 'SUPER GALLANTS'),
    _TeamData(AppImages.dcLogo, 'DELHI', 'COMBATS'),
  ];

  /// 🔥 PREMIUM GOLD PROGRESS BAR (slimmer)
  Widget _buildGoldenProgressBar() {
    return Container(
      width: 228, height: 7,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(color: const Color(0xFF07182D), border: Border.all(color: const Color(0xFFD9B76A), width: .8), borderRadius: BorderRadius.circular(3)),
      child: ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(
        value: _progress, backgroundColor: Colors.transparent,
        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF4D58B)),
      )),
    );
  }
}

class _TeamData {
  final String logo;
  final String line1;
  final String line2;
  const _TeamData(this.logo, this.line1, this.line2);
}

class _TeamColumn extends StatelessWidget {
  final List<_TeamData> teams;
  final AnimationController pulseController;
  final AnimationController entranceController;
  final bool alignRight;
  const _TeamColumn({
    required this.teams,
    required this.pulseController,
    required this.entranceController,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment:
      alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: teams
          .asMap()
          .entries
          .map((e) => _TeamRow(
        team: e.value,
        pulseController: pulseController,
        entranceController: entranceController,
        alignRight: alignRight,
        index: e.key,
        total: teams.length,
      ))
          .toList(),
    );
  }
}

/// F5 Minimal Elite franchise nameplate.
class _TeamRow extends StatelessWidget {
  final _TeamData team;
  final AnimationController pulseController;
  final AnimationController entranceController;
  final bool alignRight;
  final int index;
  final int total;

  const _TeamRow({
    required this.team,
    required this.pulseController,
    required this.entranceController,
    this.alignRight = false,
    this.index = 0,
    this.total = 1,
  });

  @override
  Widget build(BuildContext context) {
    final accents = alignRight
        ? const [Color(0xFFE9A15C), Color(0xFFE9A5CC), Color(0xFFA5DDEB), Color(0xFF62C9BC), Color(0xFF84BCE9)]
        : const [Color(0xFF84BCE9), Color(0xFFEAC45E), Color(0xFFC4A0E9), Color(0xFFE79A9A), Color(0xFFCD956C)];
    final accent = accents[index];
    return AnimatedBuilder(
      animation: Listenable.merge([pulseController, entranceController]),
      builder: (context, _) {
        final start = index / total * .65;
        final end = (start + .45).clamp(0.0, 1.0);
        final entrance = Curves.easeOutCubic.transform(((entranceController.value - start) / (end - start)).clamp(0.0, 1.0).toDouble());
        return Opacity(opacity: entrance, child: Transform.translate(
          offset: Offset((1 - entrance) * (alignRight ? 60 : -60), 0),
          child: SizedBox(width: 198, height: 54, child: Stack(children: [
            Positioned.fill(top: 3, bottom: 3, child: DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xFF102D49), borderRadius: BorderRadius.circular(5)),
            )),
            Positioned(left: alignRight ? null : 0, right: alignRight ? 0 : null, top: 3, bottom: 3,
                child: Container(width: 3, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(1)))),
            Positioned(left: alignRight ? 8 : 54, right: alignRight ? 54 : 8, top: 3, bottom: 3,
                child: Column(mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(team.line1, maxLines: 1, style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                      Text(team.line2, maxLines: 1, style: GoogleFonts.rajdhani(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                    ])),
            Positioned(left: alignRight ? 3 : 54, right: alignRight ? 54 : 3, bottom: 3,
                child: Container(height: .8, color: accent.withValues(alpha: .6))),
            Positioned(left: alignRight ? null : 8, right: alignRight ? 8 : null, top: 8,
                child: Container(width: 38, height: 38,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF07182D),
                        border: Border.all(color: accent.withValues(alpha: .15 + .25 * pulseController.value), width: .8)),
                    padding: const EdgeInsets.all(4), child: Image.asset(team.logo, fit: BoxFit.contain))),
          ])),
        ));
      },
    );
  }
}

class _ChampionshipHexagonPainter extends CustomPainter {
  const _ChampionshipHexagonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF123451), Color(0xFF061225)],
    ).createShader(rect));
    final paint = Paint()..color = const Color(0xFFBFA56A).withValues(alpha: .055)
      ..style = PaintingStyle.stroke..strokeWidth = .7;
    canvas.save();
    canvas.clipRect(rect);
    for (int i = 0; i * 36 <= size.width + 24; i++) {
      for (int j = -1; j * 41.5692 <= size.height + 24; j++) {
        final x = i * 36.0;
        final y = j * 41.5692 + (i.isOdd ? 20.7846 : 0.0);
        final path = Path()..moveTo(x - 24, y)..lineTo(x - 12, y - 20.7846)
          ..lineTo(x + 12, y - 20.7846)..lineTo(x + 24, y)
          ..lineTo(x + 12, y + 20.7846)..lineTo(x - 12, y + 20.7846)..close();
        canvas.drawPath(path, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChampionshipHexagonPainter oldDelegate) => false;
}
