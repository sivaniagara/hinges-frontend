import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/presentation/widgets/adaptive_status_bar.dart';
import '../../../../core/utils/so_loud.dart';
import '../../../mini_auction/presentation/pages/mini_auction_screen_lite.dart';
import '../widgets/play_special_ui.dart';
import 'private_room_setup_screen.dart';

class PlaySpecialScreen extends StatelessWidget {
  final MiniAuctionLiteMode? mode;

  const PlaySpecialScreen({super.key, this.mode});

  @override
  Widget build(BuildContext context) {
    return AdaptiveStatusBar(
      color: Theme.of(context).colorScheme.surface,
      child: Scaffold(
        backgroundColor: const Color(0xFF07182D),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: IgnorePointer(child: PlaySpecialBackground()),
            ),
            PlaySpecialLayout(
              title: 'PLAY SPECIAL',
              room: mode?.miniAuctionItem.name.toUpperCase(),
              content: LayoutBuilder(
                builder: (context, constraints) {
                  // F/J: both tiles wrap the larger label and icon, remain
                  // equal in size, and scale down only when space is limited.
                  final textStyle = GoogleFonts.oxanium(
                    fontSize: 20, fontWeight: FontWeight.w700,
                  );
                  final textScaler = MediaQuery.textScalerOf(context);
                  var labelWidth = 0.0;
                  var labelHeight = 0.0;
                  for (final label in ['CREATE ROOM', 'JOIN ROOM']) {
                    final painter = TextPainter(
                      text: TextSpan(text: label, style: textStyle),
                      textDirection: Directionality.of(context),
                      textScaler: textScaler,
                    )..layout();
                    labelWidth = math.max(labelWidth, painter.width);
                    labelHeight = math.max(labelHeight, painter.height);
                    painter.dispose();
                  }
                  final gap = constraints.maxWidth < 480 ? 16.0 : 26.0;
                  final available = math.max(1.0, (constraints.maxWidth - gap) / 2);
                  final tileWidth = math.min(
                    available, math.max(86.0, labelWidth) + 20,
                  );
                  final tileHeight = (86 + 12 + labelHeight + 20)
                      .clamp(128.0, 158.0).toDouble();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PlaySpecialTile(
                        label: 'CREATE ROOM',
                        icon: Icons.add_circle_outline,
                        accent: const Color(0xFFD9B76A),
                        width: tileWidth,
                        height: tileHeight,
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.selection);
                          context.push(mode == null ? '/privateRoomSetup' : '/createRoom',
                            extra: mode ?? PrivateRoomIntent.create);
                        },
                      ),
                      SizedBox(width: gap),
                      PlaySpecialTile(
                        label: 'JOIN ROOM',
                        icon: Icons.login,
                        accent: const Color(0xFF84BCE9),
                        width: tileWidth,
                        height: tileHeight,
                        onTap: () {
                          playCommonButtonFeedback(CommonButtonFeedback.selection);
                          context.push(mode == null ? '/privateRoomSetup' : '/joinRoom',
                            extra: mode ?? PrivateRoomIntent.join);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

