import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_helper.dart';

class AdService {
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  Completer<bool>? _interstitialLoad;
  Completer<bool>? _rewardedLoad;

  bool _isShowingFullScreen = false;
  bool _disposed = false;

  static const _loadTimeout = Duration(seconds: 30);

  bool get isInterstitialReady =>
      !_disposed && !_isShowingFullScreen && _interstitialAd != null;

  bool get isRewardedReady =>
      !_disposed && !_isShowingFullScreen && _rewardedAd != null;

  bool get isLoadingInterstitial => _interstitialLoad != null;
  bool get isLoadingRewarded => _rewardedLoad != null;

  // Repeat callers share the same result instead of receiving false
  // while the original request is still running.
  Future<bool> loadInterstitial() {
    if (_disposed) return Future.value(false);
    if (_interstitialAd != null) return Future.value(true);
    final pending = _interstitialLoad;
    if (pending != null) return pending.future;

    final completer = Completer<bool>();
    _interstitialLoad = completer;
    unawaited(_requestInterstitial(completer));
    return completer.future;
  }

  Future<void> _requestInterstitial(Completer<bool> completer) async {
    void finish(bool loaded) {
      if (identical(_interstitialLoad, completer)) {
        _interstitialLoad = null;
      }
      if (!completer.isCompleted) completer.complete(loaded);
    }

    final timeout = Timer(_loadTimeout, () {
      debugPrint('Interstitial ad load timed out.');
      finish(false);
    });
    // Also cancel the timeout when dispose() completes the request.
    unawaited(completer.future.then<void>((_) => timeout.cancel()));

    try {
      await InterstitialAd.load(
        adUnitId: AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || completer.isCompleted ||
                !identical(_interstitialLoad, completer)) {
              unawaited(_disposeAd(ad));
              return;
            }
            _interstitialAd = ad;
            finish(true);
          },
          onAdFailedToLoad: (error) {
            debugPrint('Interstitial failed to load: $error');
            finish(false);
          },
        ),
      );
    } catch (error) {
      debugPrint('Interstitial load exception: $error');
      finish(false);
    }
  }

  Future<bool> loadRewarded() {
    if (_disposed) return Future.value(false);
    if (_rewardedAd != null) return Future.value(true);
    final pending = _rewardedLoad;
    if (pending != null) return pending.future;

    final completer = Completer<bool>();
    _rewardedLoad = completer;
    unawaited(_requestRewarded(completer));
    return completer.future;
  }

  Future<void> _requestRewarded(Completer<bool> completer) async {
    void finish(bool loaded) {
      if (identical(_rewardedLoad, completer)) {
        _rewardedLoad = null;
      }
      if (!completer.isCompleted) completer.complete(loaded);
    }

    final timeout = Timer(_loadTimeout, () {
      debugPrint('Rewarded ad load timed out.');
      finish(false);
    });
    unawaited(completer.future.then<void>((_) => timeout.cancel()));

    try {
      await RewardedAd.load(
        adUnitId: AdHelper.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || completer.isCompleted ||
                !identical(_rewardedLoad, completer)) {
              unawaited(_disposeAd(ad));
              return;
            }
            _rewardedAd = ad;
            finish(true);
          },
          onAdFailedToLoad: (error) {
            debugPrint('Rewarded failed to load: $error');
            finish(false);
          },
        ),
      );
    } catch (error) {
      debugPrint('Rewarded load exception: $error');
      finish(false);
    }
  }

  // Preserve the existing void API and optional close callback.
  void showInterstitial({Function? onAdClosed}) {
    if (_isShowingFullScreen) return;
    final ad = _interstitialAd;
    if (_disposed || ad == null) {
      if (!_disposed) unawaited(loadInterstitial());
      _invoke(onAdClosed);
      return;
    }

    // A full-screen ad can be shown only once.
    _interstitialAd = null;
    _isShowingFullScreen = true;
    unawaited(_showInterstitial(ad, onAdClosed));
  }

  Future<void> _showInterstitial(
      InterstitialAd ad,
      Function? onAdClosed,
      ) async {
    bool finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      _isShowingFullScreen = false;
      unawaited(_disposeAd(ad));
      if (!_disposed) unawaited(loadInterstitial());
      _invoke(onAdClosed);
    }

    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(),
        onAdFailedToShowFullScreenContent: (_, error) {
          debugPrint('Interstitial failed to show: $error');
          finish();
        },
      );
      await ad.show();
    } catch (error) {
      debugPrint('Interstitial show exception: $error');
      finish();
    }
  }

  // Grant a reward exclusively in the SDK's earned-reward callback.
  // The current caller still decides the coin amount.
  void showRewarded({
    required Function onRewardEarned,
    Function? onAdClosed,
  }) {
    if (_isShowingFullScreen) return;
    final ad = _rewardedAd;
    if (_disposed || ad == null) {
      if (!_disposed) unawaited(loadRewarded());
      _invoke(onAdClosed);
      return;
    }

    _rewardedAd = null;
    _isShowingFullScreen = true;
    unawaited(_showRewarded(ad, onRewardEarned, onAdClosed));
  }

  Future<void> _showRewarded(
      RewardedAd ad,
      Function onRewardEarned,
      Function? onAdClosed,
      ) async {
    bool finished = false;
    bool earned = false;
    bool failed = false;

    void finish({bool showFailed = false}) {
      if (finished) return;
      finished = true;
      failed = showFailed;
      _isShowingFullScreen = false;
      unawaited(_disposeAd(ad));
      if (!_disposed) unawaited(loadRewarded());
      _invoke(onAdClosed);
    }

    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(),
        onAdFailedToShowFullScreenContent: (_, error) {
          debugPrint('Rewarded failed to show: $error');
          finish(showFailed: true);
        },
      );
      await ad.show(
        onUserEarnedReward: (_, reward) {
          if (earned || failed) return;
          earned = true;
          _invoke(onRewardEarned);
        },
      );
    } catch (error) {
      debugPrint('Rewarded show exception: $error');
      finish(showFailed: true);
    }
  }

  void _invoke(Function? callback) {
    if (callback == null) return;
    try {
      callback();
    } catch (error) {
      debugPrint('Ad caller callback exception: $error');
    }
  }

  Future<void> _disposeAd(Ad ad) async {
    try {
      await ad.dispose();
    } catch (error) {
      debugPrint('Ad disposal exception: $error');
    }
  }

  // Only the actual owner of this service should call dispose().
  // An in-flight full-screen ad is disposed when its callback finishes.
  void dispose() {
    if (_disposed) return;
    _disposed = true;

    final interstitial = _interstitialAd;
    final rewarded = _rewardedAd;
    _interstitialAd = null;
    _rewardedAd = null;

    final interstitialLoad = _interstitialLoad;
    final rewardedLoad = _rewardedLoad;
    _interstitialLoad = null;
    _rewardedLoad = null;

    if (interstitialLoad != null && !interstitialLoad.isCompleted) {
      interstitialLoad.complete(false);
    }
    if (rewardedLoad != null && !rewardedLoad.isCompleted) {
      rewardedLoad.complete(false);
    }

    if (interstitial != null) unawaited(_disposeAd(interstitial));
    if (rewarded != null) unawaited(_disposeAd(rewarded));
  }
}
