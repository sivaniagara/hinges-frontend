# IBL Profile — Y responsive fix
Replace these five full Dart files by merging the archive lib folder into
C:\Users\Admin\Documents\hinges-frontend. Back up the five existing files first.
Do not delete the original lib directory.

- lib/features/home/presentation/pages/profile_screen.dart
- lib/features/home/presentation/widgets/profile_ui.dart
- lib/features/home/presentation/widgets/rank_progression_card.dart
- lib/features/home/presentation/widgets/rank_progression_dialog.dart
- lib/features/home/presentation/widgets/rank_celebration_dialog.dart

Keep rank_progression.dart and rank_badge.dart as locally corrected; their
minor analyzer fixes are not overwritten. The LA1, RA1 and MA1 wrapper files,
W header, AppImages, fonts, assets, XP/reward formulas and backend remain intact.

Changes: no scroll views; bounded proportional fit when needed; PS1 two equal
panels in landscape and stacked panels in portrait. Align stat labels/values.
RP1 5x2 landscape / 2x5 portrait, no scroll. LA1/RA1/MA1 horizontal landscape,
stacked portrait, visible Continue; original custom IBL coin art. Outside
tap dismisses RP1, LA1/RA1/MA1 and logout. Back/close remain functional.
Dialog outer 8px top padding is kept before scaling inner content. No new
effects. Game/loading popups outside the profile are untouched.

Test:
flutter analyze
flutter run --dart-define=IBL_PROFILE_DEMO=true

You may hot restart if already running with that exact define. Test all three
celebrations, VIEW RANKS, tap outside each dialog, and logout cancel.

This update is frontend only, not a real reward claim. Source checked locally,
Flutter analyzer/device runtime not available in this environment. Unusually
small screens or large text settings may need proportionally smaller contents
to honor the no-scrolling requirement, so real-device verification is necessary.
