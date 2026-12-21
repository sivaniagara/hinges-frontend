import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'app_sounds.dart';

final soloud = SoLoud.instance;
AudioSource? tapSound;
AudioSource? welcome;
AudioSource? playSold;
AudioSource? playUnSold;
AudioSource? hammerSound;
AudioSource? roundBreakSound;
AudioSource? auctionStarts30Sound;

// S4: original coin-flight whoosh and reward chime.
AudioSource? rewardCollectionSound;
const _rewardCollectionAsset = 'assets/audio/ibl_reward_s4.wav';

bool _isSoundEnabled = true;
bool _isVibrationEnabled = true;

final List<AudioSource?> instructionSources = List.filled(11, null);
final List<AudioSource?> soundList = List.filled(9, null);
final List<AudioSource?> roundSources = List.filled(6, null);

Future<void> initSoLoud() async {
  await soloud.init();

  final prefs = await SharedPreferences.getInstance();
  _isSoundEnabled = prefs.getBool('isSoundOn') ?? true;
  _isVibrationEnabled = prefs.getBool('isVibrateOn') ?? true;

  tapSound = await soloud.loadAsset(AppSounds.clickSound, mode: LoadMode.memory);
  welcome = await soloud.loadAsset(AppSounds.welcome, mode: LoadMode.memory);
  playSold = await soloud.loadAsset(AppSounds.sold, mode: LoadMode.memory);
  playUnSold = await soloud.loadAsset(AppSounds.unSold, mode: LoadMode.memory);
  hammerSound = await soloud.loadAsset(AppSounds.hammer, mode: LoadMode.memory);
  roundBreakSound = await soloud.loadAsset(
    'assets/audio/Round Break.mp3',
    mode: LoadMode.memory,
  );
  auctionStarts30Sound = await soloud.loadAsset(
    'assets/audio/Auction Starts In 30 Seconds.mp3',
    mode: LoadMode.memory,
  );

  final List<String> roundSoundPaths = [
    AppSounds.round1,
    AppSounds.round2,
    AppSounds.round3,
    AppSounds.round4,
    AppSounds.round5,
    AppSounds.round6,
  ];

  for (int i = 0; i < roundSoundPaths.length; i++) {
    roundSources[i] = await soloud.loadAsset(
      roundSoundPaths[i],
      mode: LoadMode.memory,
    );
  }
  for (int i = 0; i < 11; i++) {
    instructionSources[i] = await soloud.loadAsset(
      'assets/audio/instruction_${i + 1}.mp3',
      mode: LoadMode.memory,
    );
  }
  for (int i = 0; i < 9; i++) {
    soundList[i] = await soloud.loadAsset(
      'assets/audio/${i + 1}.mp3',
      mode: LoadMode.memory,
    );
  }

  // Optional: a missing reward file must never block app initialization.
  try {
    rewardCollectionSound = await soloud.loadAsset(
      _rewardCollectionAsset,
      mode: LoadMode.memory,
    );
  } catch (error) {
    rewardCollectionSound = null;
    debugPrint('Reward sound unavailable: $error');
  }
}

void updateFeedbackSettings({bool? sound, bool? vibration}) {
  if (sound != null) _isSoundEnabled = sound;
  if (vibration != null) _isVibrationEnabled = vibration;
}

// V — COMMON SCREEN FEEDBACK
// Use through franchise allocation, not during the separate auction game.
// Call once per valid tap. Both settings are checked independently.
// V4 and V5 use the existing click asset as a temporary fallback.
enum CommonButtonFeedback {
  navigation, // V1
  standard, // V2
  selection, // V3
  confirmation, // V4
  unavailable, // V5
}

void playCommonButtonFeedback([
  CommonButtonFeedback type = CommonButtonFeedback.standard,
]) {
  if (_isVibrationEnabled) {
    unawaited(_playCommonButtonVibration());
  }
  if (!_isSoundEnabled) return;

  final source = tapSound;
  if (source == null) return;

  final volume = switch (type) {
    CommonButtonFeedback.navigation => 0.35,
    CommonButtonFeedback.standard => 0.50,
    CommonButtonFeedback.selection => 0.70,
    CommonButtonFeedback.confirmation => 0.75,
    CommonButtonFeedback.unavailable => 0.40,
  };
  _playCommonButtonSound(source, volume);
}

Future<void> _playCommonButtonVibration() async {
  try {
    if (await Vibration.hasVibrator() && _isVibrationEnabled) {
      await Vibration.vibrate(duration: 25);
    }
  } catch (error) {
    debugPrint('Common button vibration unavailable: $error');
  }
}

void _playCommonButtonSound(AudioSource source, double volume) {
  try {
    if (!_isSoundEnabled) return;
    soloud.play(source, volume: volume, paused: false);
  } catch (error) {
    debugPrint('Common button sound playback failed: $error');
  }
}

// Legacy functions below retain the original gameplay and caller behavior.
void playTap() {
  if (_isVibrationEnabled) {
    Vibration.vibrate(duration: 50);
  }
  if (!_isSoundEnabled || tapSound == null) return;
  soloud.play(tapSound!, volume: 1.0, paused: false);
}

void playVibrateOnly({int duration = 50}) {
  if (_isVibrationEnabled) Vibration.vibrate(duration: duration);
}

void playWelcome() {
  if (!_isSoundEnabled || welcome == null) return;
  soloud.play(welcome!, volume: 1.0, paused: false);
}

void playSoldAudio() {
  if (playSold == null) return;
  soloud.play(playSold!, volume: 1.0, paused: false);
}

void playUnSoldAudio() {
  if (playUnSold == null) return;
  soloud.play(playUnSold!, volume: 1.0, paused: false);
}

void playHammerAudio() {
  if (!_isSoundEnabled || hammerSound == null) return;
  soloud.play(hammerSound!, volume: 1.0, paused: false);
}

void playAuctionStarts30Audio() {
  if (!_isSoundEnabled || auctionStarts30Sound == null) return;
  soloud.play(auctionStarts30Sound!, volume: 1.0, paused: false);
}

void playRoundAudio(int round) {
  if (!_isSoundEnabled) return;
  if (round < 1 || round > roundSources.length) return;
  final source = roundSources[round - 1];
  if (source == null) return;
  soloud.play(source, volume: 1.0, paused: false);
}

void playRoundBreakAudio() {
  if (!_isSoundEnabled || roundBreakSound == null) return;
  soloud.play(roundBreakSound!, volume: 1.0, paused: false);
}

Future<void> playInstruction(
    int index, {
      required void Function() onComplete,
    }) async {
  // Preserve existing instruction audio behavior.
  final source = instructionSources[index];
  if (source == null) {
    onComplete();
    return;
  }
  source.allInstancesFinished.first.then((_) => onComplete());
  soloud.play(source, volume: 1.0, paused: false);
}

void playSoundFromList(int num) async {
  final source = soundList[num - 1];
  if (source == null) return;
  soloud.play(source, volume: 1.0, paused: false);
}

/// Called once when the reward coins start flying to the balance.
/// Honors the existing audio toggle and never blocks the coin animation.
void playRewardCollectionAudio() {
  if (!_isSoundEnabled) return;

  final source = rewardCollectionSound;
  if (source == null) return;

  try {
    soloud.play(
      source,
      volume: 0.65,
      paused: false,
    );
  } catch (error) {
    debugPrint('Reward audio playback failed: $error');
  }
}
