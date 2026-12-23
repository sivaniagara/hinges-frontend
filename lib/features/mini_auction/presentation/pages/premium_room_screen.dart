import 'package:flutter/material.dart';
import 'mini_auction_screen_lite.dart';
import 'mini_auction_lite_room_page.dart';

class PremiumRoomScreen extends StatelessWidget {
  final MiniAuctionLiteMode mode;
  const PremiumRoomScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode.miniAuctionItem.miniAuctionLiteModeEnum !=
        MiniAuctionLiteModeEnum.premium) {
      return const MiniAuctionLiteDataError(invalidRoute: true);
    }
    return MiniAuctionLiteRoomPage(mode: mode);
  }
}
