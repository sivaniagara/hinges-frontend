import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show HomeFunctionalIcons;
import '../../../../core/utils/so_loud.dart';
import '../../domain/entities/user_data_entity.dart';

class SettingScreen extends StatefulWidget {
  final UserDataEntity userData;
  const SettingScreen({super.key, required this.userData});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool isSoundOn = true;
  bool isVibrateOn = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      isSoundOn = prefs.getBool('isSoundOn') ?? true;
      isVibrateOn = prefs.getBool('isVibrateOn') ?? true;
    });
    updateFeedbackSettings(sound: isSoundOn, vibration: isVibrateOn);
  }

  Future<void> _saveSoundSetting(bool value) async {
    updateFeedbackSettings(sound: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSoundOn', value);
  }

  Future<void> _saveVibrateSetting(bool value) async {
    updateFeedbackSettings(vibration: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isVibrateOn', value);
  }

  Future<void> _openPolicy(String url) async {
    playTap();
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Show a message if the browser cannot be opened.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open the website.')),
    );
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
            child: Column(children: [
              // X/Y — exact Home Settings icon; balanced header slots.
              SizedBox(
                height: 54,
                child: Row(
                  children: [
                    const SizedBox(width: 55),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: SizedBox(
                            width: double.infinity,
                            height: 38,
                            child: CustomPaint(
                              painter: _InfoTitlePainter(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 32, vertical: 4),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(HomeFunctionalIcons.settings,
                                            size: 24,
                                            color: HomeFunctionalIcons.color),
                                        const SizedBox(width: 7),
                                        Text(
                                          'SETTINGS',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: GoogleFonts.cinzel(
                                            color: AppTheme.borderGold,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 55,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => context.pop(),
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Icon(Icons.home_outlined, size: 50,
                                color: AppTheme.borderGold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: LayoutBuilder(builder: (context, constraints) {
                return Center(child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: [
                        _tile(title: 'GAME SOUND', icon: Icons.volume_up_outlined,
                            base: const Color(0xFF123B40), accent: const Color(0xFF62C9BC),
                            active: isSoundOn, offLabel: 'MUTE', onToggle: (val) {
                              setState(() => isSoundOn = val);
                              _saveSoundSetting(val);
                              if (val) playTap();
                            }),
                        _tile(title: 'VIBRATE', icon: Icons.vibration,
                            base: const Color(0xFF123B40), accent: const Color(0xFF62C9BC),
                            active: isVibrateOn, offLabel: 'OFF', onToggle: (val) {
                              setState(() => isVibrateOn = val);
                              _saveVibrateSetting(val);
                              if (val) playVibrateOnly(duration: 50);
                            }),
                        _tile(title: 'TERMS AND CONDITIONS', icon: Icons.description_outlined,
                            base: const Color(0xFF40321C), accent: const Color(0xFFD3AE59),
                            onTap: () => _openPolicy('https://hingesgames.com/terms-and-conditions')),
                        _tile(title: 'PRIVACY POLICY', icon: Icons.verified_user_outlined,
                            base: const Color(0xFF34264C), accent: const Color(0xFFC4A0E9),
                            onTap: () => _openPolicy('https://hingesgames.com/privacy-policy')),
                      ])),
                ));
              })),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String title,
    required IconData icon,
    required Color base,
    required Color accent,
    bool? active,
    String offLabel = 'OFF',
    ValueChanged<bool>? onToggle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CustomPaint(
        painter: _HomeTilePainter(base, accent),
        child: SizedBox(
          height: 46,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Keep 134 px on standard screens; shrink only when needed.
                final width = constraints.maxWidth;
                final toggleWidth = (width * .44).clamp(0.0, 134.0).toDouble();
                return Row(
                  children: [
                    Icon(icon, color: accent, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title,
                            maxLines: 1,
                            softWrap: false,
                            style: GoogleFonts.rajdhani(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (active != null && onToggle != null)
                      Container(
                        width: toggleWidth,
                        height: 30,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF07182D),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: accent),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: _toggle('ON', active, accent,
                                    () => onToggle(true))),
                            Expanded(child: _toggle(offLabel, !active, accent,
                                    () => onToggle(false))),
                          ],
                        ),
                      )
                    else Icon(Icons.chevron_right, color: accent, size: 24),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggle(String label, bool selected, Color accent, VoidCallback onTap) {
    return Semantics(button: true, selected: selected, child: GestureDetector(
      behavior: HitTestBehavior.opaque, onTap: onTap,
      child: Container(alignment: Alignment.center,
          decoration: BoxDecoration(color: selected ? accent : Colors.transparent,
              borderRadius: BorderRadius.circular(3)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.rajdhani(
                  color: selected ? const Color(0xFF07182D) : Colors.white54,
                  fontSize: 13, fontWeight: FontWeight.w700,
                ),
              ),
            ),
          )),
    ));
  }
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
