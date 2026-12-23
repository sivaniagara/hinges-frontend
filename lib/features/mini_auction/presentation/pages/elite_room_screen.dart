import 'package:flutter/material.dart';
import 'mini_auction_screen_lite.dart';
import 'mini_auction_lite_room_page.dart';

class EliteRoomScreen extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const EliteRoomScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode.miniAuctionItem.miniAuctionLiteModeEnum !=
        MiniAuctionLiteModeEnum.elite) {
      return const MiniAuctionLiteDataError(invalidRoute: true);
    }
    return MiniAuctionLiteRoomPage(mode: mode);
  }
}
