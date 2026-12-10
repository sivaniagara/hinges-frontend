import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';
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
    final size = MediaQuery.of(context).size;
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        color: AppTheme.deepNavy,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Opacity(
                      opacity: 0.04,
                      child: Image.asset(
                        AppImages.indianBiddingLeague,
                        height: size.height * 0.85,
                        width: size.width * 0.65,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: Stack(
                      children: [
                        Center(
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(AppImages.goldenStarLine, width: 50),
                              Container(
                                width: 200,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xff082F5D),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppTheme.borderGold,
                                    width: 1.5,
                                  ),
                                ),
                                child: const GoldenTitle(
                                  title: 'SETTINGS',
                                  fontSize: 20,
                                ),
                              ),
                              Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(math.pi),
                                child: Image.asset(
                                  AppImages.goldenStarLine,
                                  width: 50,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 5,
                          top: 5,
                          child: GestureDetector(
                            onTap: () => context.pop(),
                            child: Image.asset(
                              AppImages.homeMenuIcon,
                              width: 50,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: SizedBox(
                                width: size.width * 0.80,
                                child: Column(
                                  spacing: 15,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Game Sound
                                    _buildToggleRow(
                                      leadingIcon: Icons.volume_down,
                                      icon: AppImages.soundIcon,
                                      title: 'GAME SOUND',
                                      isActive: isSoundOn,
                                      onLabel: 'ON',
                                      offLabel: 'MUTE',
                                      onIcon: Icons.volume_up,
                                      offIcon: Icons.volume_off,
                                      onToggle: (val) {
                                        setState(() => isSoundOn = val);
                                        _saveSoundSetting(val);
                                        if (val) playTap();
                                      },
                                    ),
                                    // Vibrate
                                    _buildToggleRow(
                                      leadingIcon: Icons.vibration_sharp,
                                      icon: AppImages.vibrateIcon,
                                      title: 'VIBRATE',
                                      isActive: isVibrateOn,
                                      onLabel: 'ON',
                                      offLabel: 'OFF',
                                      onIcon: Icons.vibration,
                                      offIcon: Icons.phone_android,
                                      onToggle: (val) {
                                        setState(() => isVibrateOn = val);
                                        _saveVibrateSetting(val);
                                        if (val) playVibrateOnly(duration: 50);
                                      },
                                    ),
                                    _buildNavigationTile(
                                      image: AppImages.termsAndCondition,
                                      title: 'TERMS AND CONDITIONS',
                                      onTap: () {
                                        _openPolicy('https://hingesgames.com/terms-and-conditions');
                                      },
                                    ),
                                    _buildNavigationTile(
                                      image: AppImages.privacyPolicy,
                                      title: 'PRIVACY POLICY',
                                      onTap: () {
                                        _openPolicy('https://hingesgames.com/privacy-policy');
                                      },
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    IconData? leadingIcon,
    required String icon,
    required String title,
    required bool isActive,
    required String onLabel,
    required String offLabel,
    required IconData onIcon,
    required IconData offIcon,
    required ValueChanged<bool> onToggle,
  }) {
    return SizedBox(
      width: 320,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.borderGold, width: 2),
            ),
            child: leadingIcon == null
                ? Image.asset(icon, width: 25, height: 25)
                : Icon(leadingIcon, color: AppTheme.borderGold, size: 25),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.rajdhani(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            height: 30,
            width: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(width: 1, color: AppTheme.borderGold),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      onToggle(true);
                    },
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(8),
                        ),
                        gradient: isActive
                            ? LinearGradient(
                          colors: [
                            Colors.amberAccent.shade100,
                            Colors.amber.shade50,
                            Colors.amberAccent.shade100,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            onIcon,
                            color: isActive ? Colors.black : Colors.white38,
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            onLabel,
                            style: GoogleFonts.rajdhani(
                              color: isActive ? Colors.black : Colors.white38,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      onToggle(false);
                    },
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(8),
                        ),
                        gradient: !isActive
                            ? LinearGradient(
                          colors: [
                            Colors.amberAccent.shade100,
                            Colors.amber.shade50,
                            Colors.amberAccent.shade100,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            offIcon,
                            color: !isActive ? Colors.black : Colors.white38,
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            offLabel,
                            style: GoogleFonts.rajdhani(
                              color: !isActive ? Colors.black : Colors.white38,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTile({
    required String image,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        width: 320,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xff082F5D),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderGold, width: 1),
        ),
        child: Row(
          children: [
            Image.asset(image, width: 25, height: 25),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.borderGold,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
