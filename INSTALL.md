# IBL frontend profile / rank progression

This package contains FULL Dart source files, with project-relative paths.
Copy/merge the lib folder into your existing hinges-frontend project. Back up
the existing profile_screen.dart and app_images.dart first. Do NOT delete the
rest of the lib directory. Copy the optional test file into test/.

## Replacements (2)
- lib/core/utils/app_images.dart
- lib/features/home/presentation/pages/profile_screen.dart

## New files (10)
- lib/core/presentation/widgets/w_header.dart
- lib/features/home/domain/utils/rank_progression.dart
- lib/features/home/presentation/widgets/profile_ui.dart
- lib/features/home/presentation/widgets/rank_badge.dart
- lib/features/home/presentation/widgets/rank_progression_card.dart
- lib/features/home/presentation/widgets/rank_progression_dialog.dart
- lib/features/home/presentation/widgets/rank_celebration_dialog.dart
- lib/features/home/presentation/widgets/level_up_dialog.dart
- lib/features/home/presentation/widgets/rank_up_dialog.dart
- lib/features/home/presentation/widgets/max_level_dialog.dart

Do not replace user_data_entity.dart, app_theme.dart, so_loud.dart,
dialog_box_and_bottom_sheet_utils.dart, app_router.dart or auction room files.
Those existing files are dependencies only. Other W headers are left untouched.
The new WHeader extracts the approved HN2 guest painter exactly and is reusable
for future screens.

## Assets
Confirm all 10 BD1 PNG files are already in assets/images/png/ranks/.
The pubspec.yaml assets list must include:
    - assets/images/png/ranks/
No new packages are required.

## Commands (Android Studio terminal from project root)
flutter pub get
flutter analyze
flutter test test/rank_progression_test.dart

Regular frontend run:
flutter run

Debug-only preview (Level 24, 7,500 XP + LA1, RA1, MA1 preview controls):
flutter run --dart-define=IBL_PROFILE_DEMO=true

To test a different XP, optionally add:
--dart-define=IBL_PROFILE_DEMO_XP=89100

Hot restart alone cannot change compile-time defines; stop the running app
and rerun with the desired defines. Release builds always disable demo controls.

## Scope
- A applied: PS1/PF4, D watermark, approved W geometry and 8px gap,
  existing 40px Home icon with 50px target and 10px side margin,
  V common feedback, existing Z theme, responsive grids.
- RN4, XP1, LP2 and LR1 pure calculations. Default normal UI shows Level 1 / 0 XP
  until authoritative XP arrives from the backend. Debug XP is explicitly labeled
  and never mutates the existing real coin balance or user data.
- RP1 is static. In small layouts the grid reduces columns and scrolls.
- LA1/RA1/MA1 are one-shot restrained previews with no indefinite animation;
  they present 2/3/5-second entrance windows and wait for Continue. Reduced
  motion is respected. Continue performs a brief reward pulse and existing
  S4 sound if enabled. No wallet operation or real coin-flight credit.
- XP1 calculations are not connected to auction results; daily/streak validation,
  XP persistence, claim deduplication, real balance credit, and post-result
  celebration triggers must be implemented with the backend later. Disqualified
  preview XP receives only 25% position XP before arena/friend multipliers; streak
  bonuses apply on exactly the 3rd or 5th qualified consecutive win, not stacked.
- Current source and math checked locally. Flutter/Dart SDK and device were not
  available in the workspace; analyzer and actual rendering are not yet tested.
