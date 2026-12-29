import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ads_secrets.dart';

/// Loads and presents Android interstitials without ever blocking gameplay:
/// if no ad is loaded or the cooldown is active, [showIfReady] returns `false`
/// and callers simply skip the interrupt.
class AdsService {
  AdsService._internal();
  static final AdsService instance = AdsService._internal();

  static const Duration cooldown = Duration(seconds: 60);
  static const int minWinsForWinAd = 3;
  static const int minWinsForRestartAd = 2;

  static bool shouldShowAdOnWin(int winsAfterIncrement) =>
      winsAfterIncrement >= minWinsForWinAd;

  static bool shouldShowAdOnRestart(int totalWins) =>
      totalWins >= minWinsForRestartAd;

  /// Unit ID público de teste em debug. Em release usa o real de
  /// `lib/config/ads_secrets.dart` (gitignored). Override p/ CI:
  /// --dart-define=ADS_INTERSTITIAL_ID=ca-app-pub-.../...
  static const String adUnitId = String.fromEnvironment(
    'ADS_INTERSTITIAL_ID',
    defaultValue: kDebugMode
        ? 'ca-app-pub-3940256099942544/1033173712'
        : adsInterstitialUnitId,
  );

  bool get _enabled => !kIsWeb && Platform.isAndroid;

  InterstitialAd? _ad;
  DateTime? _lastShown;

  Future<void> init() async {
    if (!_enabled) return;
    await MobileAds.instance.initialize();
    _loadAd();
  }

  void _loadAd() {
    if (!_enabled || _ad != null) return;
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) => _ad = ad,
        onAdFailedToLoad: (LoadAdError error) => _ad = null,
      ),
    );
  }

  /// Shows the interstitial now if one is loaded and the cooldown has elapsed.
  /// Resolves with `true` once the ad is closed, so callers know when to pop
  /// the route; resolves with `false` when nothing should be shown.
  Future<bool> showIfReady() async {
    if (!_enabled || _ad == null) return false;
    if (_lastShown != null &&
        DateTime.now().difference(_lastShown!) < cooldown) {
      return false;
    }
    final ad = _ad!;
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => _handleDismissed(ad, completer),
      onAdFailedToShowFullScreenContent: (ad, error) =>
          _handleDismissed(ad, completer),
    );
    try {
      await ad.show();
    } catch (_) {
      ad.dispose();
      _ad = null;
      _loadAd();
      if (!completer.isCompleted) completer.complete(false);
      return false;
    }
    _lastShown = DateTime.now();
    return completer.future;
  }

  void _handleDismissed(InterstitialAd ad, Completer<bool> completer) {
    ad.dispose();
    _ad = null;
    _loadAd();
    if (!completer.isCompleted) completer.complete(true);
  }
}