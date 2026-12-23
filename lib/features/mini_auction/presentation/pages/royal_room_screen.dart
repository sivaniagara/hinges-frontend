import 'package:flutter/material.dart';
import 'mini_auction_screen_lite.dart';
import 'mini_auction_lite_room_page.dart';

class RoyalRoomScreen extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const RoyalRoomScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode.miniAuctionItem.miniAuctionLiteModeEnum !=
        MiniAuctionLiteModeEnum.royal) {
      return const MiniAuctionLiteDataError(invalidRoute: true);
    }
    return MiniAuctionLiteRoomPage(mode: mode);
  }
}
