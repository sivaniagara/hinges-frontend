import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:hinges_frontend/features/home/presentation/pages/home_screen.dart'
    show AuctionModeEnum, AuctionModePalette, HomeFunctionalIcons;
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
  bool _isErrorDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        isSoundOn = prefs.getBool('isSoundOn') ?? true;
        isVibrateOn = prefs.getBool('isVibrateOn') ?? true;
      });
      updateFeedbackSettings(sound: isSoundOn, vibration: isVibrateOn);
    } catch (error) {
      debugPrint('Settings load failed: $error');
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showSettingsError('PLEASE TRY AGAIN LATER');
        }
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  Future<void> _saveSoundSetting(bool value) async {
    // H: apply the setting before the button feedback.
    updateFeedbackSettings(sound: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setBool('isSoundOn', value);
      if (!saved) {
        await _showSettingsError('PLEASE TRY AGAIN');
      }
    } catch (error) {
      debugPrint('Sound preference save failed: $error');
      await _showSettingsError('PLEASE TRY AGAIN');
    }
  }

  Future<void> _saveVibrateSetting(bool value) async {
    updateFeedbackSettings(vibration: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setBool('isVibrateOn', value);
      if (!saved) {
        await _showSettingsError('PLEASE TRY AGAIN');
      }
    } catch (error) {
      debugPrint('Vibration preference save failed: $error');
      await _showSettingsError('PLEASE TRY AGAIN');
    }
  }

  Future<void> _openPolicy(String url) async {
    playCommonButtonFeedback(CommonButtonFeedback.standard);
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (error) {
      debugPrint('Policy launch failed: $error');
    }
    await _showSettingsError('PLEASE TRY AGAIN LATER');
  }

  // N + I: the same EP1 angular plate and CB1 OK design as Google login.
  Future<void> _showSettingsError(String message) async {
    if (!mounted || _isErrorDialogOpen ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _isErrorDialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 300),
          child: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: CustomPaint(
                painter: const _E4DialogPainter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFF4D58B),
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'SOMETHING WENT WRONG\n$message',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // F: 44 px touch height; CB1 stays 34 px high.
                      SizedBox(
                        height: 44,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF082F5D),
                            backgroundColor: Colors.transparent,
                            minimumSize: const Size(48, 44),
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.standard,
                            shape: BeveledRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            textStyle: GoogleFonts.oxanium(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            playCommonButtonFeedback(
                              CommonButtonFeedback.standard,
                            );
                            Navigator.of(dialogContext).pop();
                          },
                          child: CustomPaint(
                            painter: const _ErrorOkButtonPainter(),
                            child: SizedBox(
                              height: 34,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                child: Center(
                                  widthFactor: 1,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: const Text('OK'),
                                  ),
                                ),
                              ),
                            ),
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
    } finally {
      _isErrorDialogOpen = false;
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
            child: Column(children: [
              // I + K + F: 12 px header top gap, symmetric 10 px
              // side margins, 40 px Home icon in a 50 px touch area.
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                child: SizedBox(
                  height: 54,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final side = math.min(50.0, constraints.maxWidth * .22);
                      return Row(
                        children: [
                          SizedBox(width: side),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 280),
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
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: side,
                            height: 50,
                            child: Semantics(
                              button: true,
                              label: 'Home',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  playCommonButtonFeedback(
                                    CommonButtonFeedback.navigation,
                                  );
                                  context.pop();
                                },
                                child: Center(
                                  child: SizedBox.square(
                                    dimension: math.min(42.0, side),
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
                                          size: math.min(32.0, side * 0.76),
                                          color: AppTheme.borderGold,
                                        ),
                                      ),
                                    ),
                                  ),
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
              Expanded(child: LayoutBuilder(builder: (context, constraints) {
                return Center(child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        _tile(title: 'GAME SOUND', icon: Icons.volume_up_outlined,
                            palette: AuctionModePalette.of(AuctionModeEnum.miniAuctionLite),
                            active: isSoundOn, offLabel: 'OFF', onToggle: (val) {
                              setState(() => isSoundOn = val);
                              _saveSoundSetting(val);
                              // New preference takes effect before H feedback.
                              playCommonButtonFeedback(
                                CommonButtonFeedback.standard,
                              );
                            }),
                        const SizedBox(height: 10),
                        _tile(title: 'VIBRATE', icon: Icons.vibration,
                            palette: AuctionModePalette.of(AuctionModeEnum.miniAuctionPro),
                            active: isVibrateOn, offLabel: 'OFF', onToggle: (val) {
                              setState(() => isVibrateOn = val);
                              _saveVibrateSetting(val);
                              // New preference takes effect before H feedback.
                              playCommonButtonFeedback(
                                CommonButtonFeedback.standard,
                              );
                            }),
                        // J / ST1: separate preferences from legal information.
                        const SizedBox(height: 28),
                        _tile(title: 'TERMS AND CONDITIONS', icon: Icons.description_outlined,
                            palette: AuctionModePalette.of(AuctionModeEnum.megaAuctionLite),
                            onTap: () => _openPolicy('https://hingesgames.com/terms-and-conditions')),
                        const SizedBox(height: 10),
                        _tile(title: 'PRIVACY POLICY', icon: Icons.verified_user_outlined,
                            palette: AuctionModePalette.of(AuctionModeEnum.megaAuctionPro),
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

  static const _labelSpecs = <String, bool>{
    'GAME SOUND': true,
    'VIBRATE': true,
    'TERMS AND CONDITIONS': false,
    'PRIVACY POLICY': false,
  };

  // K/F: a common readable font size, calculated from the available room
  // for each label (toggle rows need more room for their controls).
  TextStyle _tileLabelStyle(
      BuildContext context,
      double actionLabelWidth,
      double policyLabelWidth,
      ) {
    final style = GoogleFonts.oxanium(
      color: Colors.white,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    final resolved = DefaultTextStyle.of(context).style.merge(style);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double factor = 1;
    for (final entry in _labelSpecs.entries) {
      painter.text = TextSpan(text: entry.key, style: resolved);
      painter.layout();
      final available = entry.value ? actionLabelWidth : policyLabelWidth;
      final ratio = math.max(0.0, available - 2) /
          math.max(1.0, painter.width);
      factor = math.min(factor, ratio);
    }
    painter.dispose();
    return style.copyWith(fontSize: 15.0 * factor.clamp(.1, 1.0).toDouble());
  }

  Widget _tile({
    required String title,
    required IconData icon,
    required AuctionModePalette palette,
    bool? active,
    String offLabel = 'OFF',
    ValueChanged<bool>? onToggle,
    VoidCallback? onTap,
  }) {
    final accent = palette.accent;
    final toggle = active != null && onToggle != null;

    Widget controls(double width) {
      // Explicit local checks keep nullable values promoted and restore ON.
      final current = active;
      final change = onToggle;
      if (current == null || change == null) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        width: width,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The visible CB-style toggle stays 26 px tall. Its touch areas
            // extend vertically, within the 46 px main tile.
            Positioned(
              left: 0,
              right: 0,
              height: 26,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF07182D),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: accent),
                ),
              ),
            ),
            Positioned.fill(
              child: Row(
                children: [
                  Expanded(
                    child: _toggle('ON', current, accent,
                            () => change(true)),
                  ),
                  Expanded(
                    child: _toggle(offLabel, !current, accent,
                            () => change(false)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget policyArrow(double touchWidth) {
      return Semantics(
        button: true,
        label: 'Open $title',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: touchWidth,
            height: 44,
            child: Center(
              child: Icon(
                Icons.chevron_right,
                color: accent,
                size: math.min(24.0, touchWidth),
              ),
            ),
          ),
        ),
      );
    }

    return CustomPaint(
      painter: _HomeTilePainter(palette.base, accent, palette.dark),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final toggleWidth = math.min(118.0, width * .44);
            // The existing 14 px padding plus this 16 px space gives
            // 30 px right clearance from the decorative tile border.
            final toggleInset = math.min(16.0, width * .06);
            final iconSize = math.min(26.0, width * .12);
            final iconGap = math.min(10.0, width * .04);
            final actionGap = math.min(8.0, width * .03);
            final arrowTouch = math.min(44.0, width * .35);

            // F: if genuinely narrow, let the content wrap and let controls
            // sit on their own row rather than intersecting other elements.
            if (width < 230) {
              final wrappedStyle = GoogleFonts.oxanium(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              );
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: accent, size: iconSize),
                          SizedBox(width: iconGap),
                          Expanded(
                            child: Text(title, style: wrappedStyle),
                          ),
                          if (!toggle) ...[
                            SizedBox(width: actionGap),
                            policyArrow(arrowTouch),
                          ],
                        ],
                      ),
                      if (toggle) ...[
                        const SizedBox(height: 6),
                        controls(math.min(118.0, width)),
                      ],
                    ],
                  ),
                ),
              );
            }

            final labelRoom = width - iconSize - iconGap - actionGap;
            final labelStyle = _tileLabelStyle(
              context,
              labelRoom - toggleWidth - toggleInset,
              labelRoom - arrowTouch,
            );
            return SizedBox(
              height: 46,
              width: double.infinity,
              child: Row(
                children: [
                  Icon(icon, color: accent, size: iconSize),
                  SizedBox(width: iconGap),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          maxLines: 1,
                          softWrap: false,
                          style: labelStyle,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: actionGap),
                  if (toggle) ...[
                    controls(toggleWidth),
                    SizedBox(width: toggleInset),
                  ] else
                    policyArrow(arrowTouch),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _toggle(String label, bool selected, Color accent, VoidCallback onTap) {
    const labels = ['ON', 'MUTE', 'OFF'];
    final style = GoogleFonts.oxanium(
      color: selected ? const Color(0xFF07182D) : Colors.white54,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Center(
            child: Container(
              height: 22,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      for (final value in labels)
                        Visibility(
                          visible: value == label,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Text(
                            value,
                            maxLines: 1,
                            softWrap: false,
                            style: style,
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
    );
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
  final Color base, accent, dark;
  _HomeTilePainter(this.base, this.accent, this.dark);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w < 2 || h < 2) return;
    final c = math.min(10.0, math.min(w, h) / 4);
    final path = Path()..moveTo(c, 1)..lineTo(w-c, 1)..lineTo(w-1, c)
      ..lineTo(w-1, h-c)..lineTo(w-c, h-1)..lineTo(c, h-1)..lineTo(1, h-c)..lineTo(1, c)..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [base, dark])
        .createShader(Offset.zero & size));
    final p = Paint()..color = accent..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawPath(path, p);
    if (w >= 58 && h >= 30) {
      final corners = Path()..moveTo(6, 29)..lineTo(6, 13)..lineTo(13, 6)..lineTo(29, 6)
        ..moveTo(w-29, h-6)..lineTo(w-13, h-6)..lineTo(w-6, h-13)..lineTo(w-6, h-29);
      canvas.drawPath(corners, p..strokeWidth = 2);
    }
  }
  @override
  bool shouldRepaint(covariant _HomeTilePainter oldDelegate) => oldDelegate.base != base || oldDelegate.accent != accent || oldDelegate.dark != dark;
}

/// G/I — approved HN2 header for Settings.
class _InfoTitlePainter extends CustomPainter {
  Color get accent => AppTheme.borderGold;
  static const Color base = Color(0xFF19466B);
  static const Color dark = Color(0xFF061C38);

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

    // HN2's slim upper and lower inset rails.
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
      ..color = const Color(0xFFF4D58B)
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

/// Existing EP1 Google-login error plate.
class _E4DialogPainter extends CustomPainter {
  const _E4DialogPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 4 || h < 4) return;
    final cut = math.min(12.0, math.min(w, h) / 4);
    final plate = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();
    canvas.drawPath(
      plate,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF19466B), Color(0xFF061C38)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      plate,
      Paint()
        ..color = const Color(0xFFD9B76A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.bevel,
    );
  }

  @override
  bool shouldRepaint(covariant _E4DialogPainter oldDelegate) => false;
}

/// Existing CB1 metallic-gold OK button.
class _ErrorOkButtonPainter extends CustomPainter {
  const _ErrorOkButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 2 || h < 2) return;
    final cut = math.min(8.0, math.min(w, h) / 4);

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

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF4D58B),
            Color(0xFFD6A63F),
            Color(0xFFB1812D),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE7A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.bevel,
    );
  }

  @override
  bool shouldRepaint(covariant _ErrorOkButtonPainter oldDelegate) => false;
}
