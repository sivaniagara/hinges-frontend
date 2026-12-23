IBL — PFH1 + A + V (frontend stage; W server completion pending)

INSTALL
1. Back up your current Flutter project or commit your current files.
2. Extract this ZIP outside your project. Copy its lib folder into the root of
   hinges-frontend (the folder containing pubspec.yaml) and merge directories.
   Replace only the six listed Dart files. If you have edited those files since
   the last shared versions, merge your local adjustments rather than blindly
   replacing them.
3. Do not delete mini_auction_screen.dart (compatibility export), classic_room_screen.dart,
   premium_room_screen.dart, elite_room_screen.dart, royal_room_screen.dart,
   or mini_auction_lite_room_page.dart. The old routes remain for compatibility.
4. From the project root: flutter analyze, then flutter run. No dependency or
   asset changes are introduced.

WHAT CHANGED
- Home: gold Play with Friends next to the existing functional icons; 15-character
  display-only name cap; existing auction tiles, rewards, and background retained.
- Public Mini Auction Lite: each unlocked arena sends the original normalMatch
  payload directly to /game, after the existing balance check; locked arenas
  stay locked.
- Private: Home opens Play with Friends without requiring a mode. Create and
  Join choose an unlocked Mini Auction Lite arena (legacy server requirement),
  then reuse the original room-code routes. Any join attempt checks the displayed
  standard arena fee against the latest loaded balance. Create checks before
  requesting a room code and again before entering a room.
- The creator can enter a proposed custom fee. Different fees are preview-only;
  a live room can only be created at the existing server-defined fee.
- Insufficient funds: reuse the existing IC2 dialog and the current reward
  handler (CS3 stack flight, S4 sound, same reward event; no local credit).
- No backend, server, wallet protocol, or gameplay changes. Join does not
  discover or validate the host's fee; it temporarily requires the host's arena.

TEST ON DEVICE
- Home with 15-character username and large balance, small/medium landscape.
- Classic: starts existing online allocation. Others: lock/unlock behavior
  and direct allocation once unlocked; not forcibly opened for testing.
- Play With Friends -> Create: normal fee, custom preview (cannot create),
  insufficient balance, back navigation, room-code generation at normal fee.
- Join: empty code, normal balance, insufficient balance, Watch Ad, Buy Coins,
  Close/outside dismiss. Retry after coins are credited.
- Home existing Ad Rewards, shop, settings, profile, exit, rule book.
- No SDK/project-wide build in this workspace: static review only.

B / W FOLLOW-UP
Server-authoritative room settings and room-code lookup, custom fee validation,
wallet deductions/reservations/refunds, concurrent joins and payout integrity.
No custom-fee room is represented as active before those rules exist.
