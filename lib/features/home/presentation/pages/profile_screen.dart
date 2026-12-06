import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

//import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_images.dart';
//import '../../../../core/utils/app_sounds.dart';
//import '../../../../core/utils/audio_manager.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../login/presentation/bloc/user_auth_bloc.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';
import '../../domain/entities/user_data_entity.dart';
//import '../widgets/app_background.dart';

class ProfileScreen extends StatelessWidget {
  final UserDataEntity userData;
  const ProfileScreen({super.key, required this.userData});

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
            fit: StackFit.expand,
            children: [
              // IBL background pattern — upright, staggered logos
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRect(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const double logoSize = 55;
                        const double horizontalGap = 110;
                        const double verticalGap = 90;
                        final columns =
                            (constraints.maxWidth / horizontalGap).ceil() + 1;
                        final rows =
                            (constraints.maxHeight / verticalGap).ceil() + 1;

                        return Opacity(
                          opacity: 0.06,
                          child: Stack(
                            children: [
                              for (int row = 0; row < rows; row++)
                                for (int col = -1; col < columns; col++)
                                  Positioned(
                                    left: col * horizontalGap +
                                        (row.isOdd ? horizontalGap / 2 : 0) + 15,
                                    top: row * verticalGap + 10,
                                    child: Image.asset(
                                      AppImages.indianBiddingLeague,
                                      width: logoSize,
                                      height: logoSize,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                            ],
                          ),
                        );
                      },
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
                              Image.asset(
                                AppImages.goldenStarLine,
                                width: 50,
                              ),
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
                                  title: 'USER PROFILE',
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
                            onTap: () {
                              playVibrateOnly(duration: 10);
                              context.pop();
                            },
                            child: Image.asset(
                              AppImages.homeMenuIcon,
                              width: 50, // A Size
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
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SizedBox(
                                width: size.width * 0.78,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 4,
                                  children: [
                                    Row(
                                      spacing: 8,
                                      children: [
                                        _profileCell(Image.asset(
                                          AppImages.user,
                                          width: 40,
                                          height: 40,
                                          fit: BoxFit.contain,
                                        )),
                                        _profileCell(Text(
                                          userData.userName,
                                          style: GoogleFonts.rajdhani(color: AppTheme.borderGold, fontSize: 14, fontWeight: FontWeight.bold),
                                          )),
                                        _profileCell(Row(
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: 5,
                                          children: [
                                            FaIcon(FontAwesomeIcons.google, color: AppTheme.borderGold, size: 12),
                                            Text('LOGGED IN WITH GOOGLE', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                          ],
                                        )),
                                      ],
                                    ),
                                    Row(
                                      spacing: 8,
                                      children: [
                                        _profileCell(Text(
                                          'IBL ID : ${userData.userId.split('').take(6).join('').toUpperCase()}',
                                          style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                        )),
                                        _profileCell(Row(
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: 6,
                                          children: [
                                            Image.asset(AppImages.coinsIcon, width: 20, height: 20, fit: BoxFit.contain),
                                            Text('AVAILABLE COINS', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                            Text(userData.coinWon.toString(), style: GoogleFonts.rajdhani(color: AppTheme.borderGold, fontSize: 12, fontWeight: FontWeight.bold)),
                                          ],
                                        )),
                                        _profileCell(GestureDetector(
                                          onTap: () {
                                            playSoundFromList(4);
                                            showLogoutDialog(context);
                                          },
                                          child: Container(
                                            width: 120,
                                            height: 30,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: const Color(0xff082F5D),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: AppTheme.borderGold, width: 1.5),
                                            ),
                                            child: Text('LOG OUT', style: GoogleFonts.rajdhani(color: AppTheme.borderGold, fontSize: 14, fontWeight: FontWeight.bold)),
                                          ),
                                        )),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 0),
                              Transform.translate(
                                offset: const Offset(0, -8),
                                child: Row(
                                  spacing: 10,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GoldenChamberCard(
                                      image: AppImages.playedIcon,
                                      title: 'AUCTION PLAYED',
                                      value: userData.gamePlayed.toString(),
                                      color: Color(0xff284441),
                                    ),
                                    GoldenChamberCard(
                                      image: AppImages.qualifiedIcon,
                                      title: 'QUALIFIED',
                                      value: userData.qualified.toString(),
                                      color: Color(0xff284441),
                                    ),
                                    GoldenChamberCard(
                                      image: AppImages.unqualifiedIcon,
                                      title: 'DISQUALIFIED',
                                      value: userData.disqualified.toString(),
                                      color: Color(0xff284441),
                                    ),
                                  ],
                                ),
                              ),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 10,
                                children: [
                                  Image.asset(
                                    AppImages.goldenStarLine,
                                    width: 50,
                                    fit: BoxFit.contain,
                                  ),
                                  Text(
                                    'ACHIEVEMENTS',
                                    style: GoogleFonts.rajdhani(
                                      color: AppTheme.borderGold,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.rotationY(math.pi),
                                    child: Image.asset(
                                      AppImages.goldenStarLine,
                                      width: 50,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 10,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  GoldenChamberCard(
                                    image: AppImages.firstPrize,
                                    title: 'FIRST PRIZE',
                                    value: userData.firstPrice.toString(),
                                    color: Colors.black45,
                                  ),
                                  GoldenChamberCard(
                                    image: AppImages.secondPrize,
                                    title: 'SECOND PRIZE',
                                    value: userData.secondPrice.toString(),
                                    color: Colors.black45,
                                  ),
                                  GoldenChamberCard(
                                    image: AppImages.thirdPrize,
                                    title: 'THIRD PRIZE',
                                    value: userData.thirdPrice.toString(),
                                    color: Colors.black45,
                                  ),
                                ],
                              ),
                            ],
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

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: GoldenLogOutDialog(),
        );
      },
    );
  }
}

class GoldenLogOutDialog extends StatelessWidget {
  const GoldenLogOutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 390,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff012255),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderGold, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ARE YOU SURE YOU WANT TO LOG OUT?',
            textAlign: TextAlign.center,
            style: GoogleFonts.rajdhani(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: _buildButton(
                  title: 'YES',
                  onTap: () {
                    context.read<UserAuthBloc>().add(SignOutRequested());
                    context.go('/login');
                  },
                ),
              ),
              const SizedBox(width: 20),
              Flexible(
                child: _buildButton(
                  title: 'NO',
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: title == 'YES'
              ? const Color(0xff000F3A)
              : const Color(0xff370000),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.borderGold, width: 1.5),
        ),
        child: Text(
          title,
          style: GoogleFonts.rajdhani(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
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



// Uniform profile grid cell.
Widget _profileCell(Widget child) {
  return Expanded(
    child: SizedBox(
      height: 40,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: child,
        ),
      ),
    ),
  );
}
