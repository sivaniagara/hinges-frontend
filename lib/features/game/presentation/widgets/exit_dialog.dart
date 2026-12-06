
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../login/presentation/widgets/shared_decorations.dart';
import '../bloc/game_bloc.dart';

class ExitDialog extends StatelessWidget {
  final String title;
  final VoidCallback? onTapYes;

  const ExitDialog({
    super.key,
    this.title = 'ARE YOU SURE YOU WANT TO QUIT',
    this.onTapYes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500,
      height: 160,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 20,
      ),

      // Same container style as SHOP heading
      decoration: BoxDecoration(
        color: const Color(0xff082F5D),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppTheme.borderGold,
          width: 1.5,
        ),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          GoldenTitle(
            title: title,
            fontSize: 18,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // YES BUTTON
              GestureDetector(
                onTap: () {
                  if (onTapYes != null) {
                    onTapYes!();
                    return;
                  }

                  final homeState =
                      context.read<HomeBloc>().state;

                  final gameState =
                      context.read<GameBloc>().state;

                  if (homeState is HomeLoaded &&
                      gameState is GameLoaded) {
                    context.read<GameBloc>().add(
                      ExitMatch(
                        userId: homeState.userData.userId,
                        matchId: gameState.gameData.matchId,
                      ),
                    );
                  }
                },
                child: Container(
                  width: 150,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xff000F3A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.borderGold,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'YES',
                      style: GoogleFonts.rajdhani(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),

              // NO BUTTON
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  width: 150,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xff370000),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.borderGold,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'NO',
                      style: GoogleFonts.rajdhani(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
