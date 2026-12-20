import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ad_event.dart';
import 'ad_state.dart';
import '../../../core/ads/ad_service.dart';

class AdBloc extends Bloc<AdEvent, AdState> {
  final AdService adService;

  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;

  AdBloc(this.adService) : super(AdInitial()) {
    on<LoadInterstitialAd>((event, emit) async {
      if (_loadingInterstitial) return;
      _loadingInterstitial = true;
      emit(InterstitialAdLoading());

      try {
        final loaded = await adService.loadInterstitial();
        if (!emit.isDone) {
          emit(loaded ? InterstitialAdReady() : InterstitialAdFailedToLoad());
        }
      } catch (error) {
        debugPrint('Interstitial BLoC error: $error');
        if (!emit.isDone) emit(InterstitialAdFailedToLoad());
      } finally {
        _loadingInterstitial = false;
      }
    });

    on<ShowInterstitialAd>((event, emit) {
      adService.showInterstitial(onAdClosed: event.onAdClosed);
    });

    on<LoadRewardedAd>((event, emit) async {
      if (_loadingRewarded) return;
      _loadingRewarded = true;
      emit(RewardedAdLoading());

      try {
        final loaded = await adService.loadRewarded();
        if (!emit.isDone) {
          emit(loaded ? RewardedAdReady() : RewardedAdFailedToLoad());
        }
      } catch (error) {
        debugPrint('Rewarded BLoC error: $error');
        if (!emit.isDone) emit(RewardedAdFailedToLoad());
      } finally {
        _loadingRewarded = false;
      }
    });

    on<ShowRewardedAd>((event, emit) {
      adService.showRewarded(
        onRewardEarned: event.onRewardEarned,
        onAdClosed: event.onAdClosed,
      );
    });
  }
}
