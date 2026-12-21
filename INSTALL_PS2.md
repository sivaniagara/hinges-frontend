# IBL Profile — PS2 + PF4 + A (frontend only)
Finalized 22 December 2026.

This is an UPDATE for the previously installed IBL profile/rank frontend.
All five files are complete replacements, NOT snippets.

1. Back up the five files listed below in your existing project.
2. Extract IBL_profile_PS2.zip.
3. Merge the extracted lib folder into C:\Users\Admin\Documents\hinges-frontend.
   Accept replacement of the five listed Dart files. Never delete the existing lib.
4. Run the commands from the existing Flutter project root:
   flutter analyze
   flutter run --dart-define=IBL_PROFILE_DEMO=true

## Full Dart files in the archive
- lib/features/home/presentation/pages/profile_screen.dart
- lib/features/home/presentation/widgets/profile_ui.dart
- lib/features/home/presentation/widgets/rank_progression_card.dart
- lib/features/home/presentation/widgets/rank_progression_dialog.dart
- lib/features/home/presentation/widgets/rank_celebration_dialog.dart

Keep the installed rank_progression.dart, rank_badge.dart, level_up_dialog.dart,
rank_up_dialog.dart, max_level_dialog.dart, w_header.dart, app_images.dart,
app_theme.dart, so_loud.dart, user_data_entity.dart and app_router.dart unchanged.
Keep all 10 BD1 PNGs and their existing pubspec.yaml asset declaration.
This preserves your earlier analyzer corrections and all XP/reward formulas.
No dependency changes, no backend/API changes, no auction-room changes.

## Design
- PS2: separate equal-width paired User Info / Rank Info and Auction Info /
  Achievements panels in landscape. The same four panels stack on narrow
  portrait screens, using bounded proportional fitting without scrolling.
- User Info: avatar, current level and rank name together; real username,
  login provider, IBL ID, available coins and logout to the right.
- Rank Info: existing BD1 PNG, XP bar, XP needed for next level, total XP
  and View Ranks. Same progression snapshot as user info.
- Z: old source palette, #123451 to #061225 screen gradient, #102D49 panels,
  clipped corners with inset accents, old six individual stat tile palettes
  and muted burgundy logout. Gold is AppTheme.borderGold.
- PF4: Cinzel headings, Roboto Condensed body/numbers; no Rajdhani in these
  five files. No D watermarks.
- W: reuse installed universal W header, parent 8 logical px top gap.
  X: visible 40 logical px Home icon, 50 logical px hit target.
- V: common button feedback before gameplay; existing auction-room logic unchanged.
- Y: no scroll views in any of these five files. Profile and the RP1,
  LA1/RA1/MA1 and logout pop-ups fit within viewport constraints. All four
  popup types retain outside-tap dismissal (as well as actions/back).
  Unusually short screens and larger text settings may reduce content and
  touch-target sizes proportionally to fit; check on real devices.
- LA1/RA1/MA1 existing restrained celebrations remain unchanged.
- No real XP, coin awards, persistence or claim logic is implemented here.

## Preview and checks
Normal run shows the default Level 1 / 0 XP placeholder until authoritative XP
is implemented. Debug-only demo shows Level 24 / Talent Scout / 7,500 XP and
three preview buttons. It does not change your real balance, user or history.
To test level 100, stop the app and rerun with:
flutter run --dart-define=IBL_PROFILE_DEMO=true --dart-define=IBL_PROFILE_DEMO_XP=106920

Test View Ranks, all three celebrations, all popups by tapping outside, cancel
logout, Home icon, long user name, longest rank title, sound/vibration settings,
and at least two landscape phone aspect ratios.
Source and archive checked locally; Flutter/Dart SDK and a real device were
not available here. Analyzer and rendering are not verified yet.
