import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'premium_service.dart';

class AdsService {
  // Production ads. Flip to true only while developing (avoids invalid clicks on your own ads).
  static const bool useTestAds = false;
  static const String testBannerAndroid = "ca-app-pub-3940256099942544/6300978111";
  static const String testBannerIOS = "ca-app-pub-3940256099942544/2934735716";
  static const String testInterstitialAndroid = "ca-app-pub-3940256099942544/1033173712";
  static const String testInterstitialIOS = "ca-app-pub-3940256099942544/4411468910";
  static const String testRewardedAndroid = "ca-app-pub-3940256099942544/5224354917";
  static const String testRewardedIOS = "ca-app-pub-3940256099942544/1712485313";
  // Interstitial pacing: shown after every Nth save/payment/export, with a cooldown.
  static const int interstitialEveryN = 2;
  static const int interstitialCooldownSeconds = 45;
  static const String realBannerAndroid = "ca-app-pub-7907927018299282/2611328104";
  static const String realBannerIOS = testBannerIOS;
  static const String realInterstitialAndroid = "ca-app-pub-7907927018299282/2475596739";
  static const String realInterstitialIOS = testInterstitialIOS;
  static const String realRewardedAndroid = "ca-app-pub-7907927018299282/9543392957";
  static const String realRewardedIOS = testRewardedIOS;

  static String _pick(String ta, String ti, String ra, String ri) =>
      Platform.isAndroid ? (useTestAds ? ta : ra) : (useTestAds ? ti : ri);
  static String get bannerId => _pick(testBannerAndroid, testBannerIOS, realBannerAndroid, realBannerIOS);
  static String get interstitialId =>
      _pick(testInterstitialAndroid, testInterstitialIOS, realInterstitialAndroid, realInterstitialIOS);
  static String get rewardedId => _pick(testRewardedAndroid, testRewardedIOS, realRewardedAndroid, realRewardedIOS);

  static InterstitialAd? _inter;
  static RewardedAd? _rew;
  static int _actions = 0;
  static DateTime? _last;

  static Future<void> init() async {
    try {
      await MobileAds.instance.initialize();
      _loadInterstitial();
      _loadRewarded();
    } catch (_) {}
  }

  static Future<void> _loadInterstitial() async {
    try {
      await InterstitialAd.load(
        adUnitId: interstitialId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: (ad) => _inter = ad, onAdFailedToLoad: (e) => _inter = null),
      );
    } catch (_) {}
  }

  static Future<void> _loadRewarded() async {
    try {
      await RewardedAd.load(
        adUnitId: rewardedId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rew = ad, onAdFailedToLoad: (e) => _rew = null),
      );
    } catch (_) {}
  }

  static bool isPremiumUnlocked() => PremiumService.active;

  /// Call after saving a credit or payment: shows interstitial every 3rd action, 60s cooldown.
  static void onUserAction() {
    _actions++;
    if (_actions % interstitialEveryN != 0) return;
    if (_last != null && DateTime.now().difference(_last!).inSeconds < interstitialCooldownSeconds) return;
    showInterstitial();
  }

  static void showInterstitial() {
    try {
      final ad = _inter;
      if (ad == null || isPremiumUnlocked()) {
        if (ad == null) _loadInterstitial();
        return;
      }
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) { a.dispose(); _loadInterstitial(); },
        onAdFailedToShowFullScreenContent: (a, e) { a.dispose(); _loadInterstitial(); },
      );
      _inter = null;
      _last = DateTime.now();
      ad.show();
    } catch (_) {}
  }

  static Future<void> showRewarded(BuildContext ctx, Future<void> Function() onReward) async {
    Future<void> fallback() async {
      if (useTestAds) {
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Ad unavailable - Premium unlocked for testing')));
        }
        await onReward();
      } else if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Ad not ready yet. Please try again in a moment.')));
      }
    }

    final ad = _rew;
    if (ad == null) {
      _loadRewarded();
      await fallback();
      return;
    }
    try {
      _rew = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) { a.dispose(); _loadRewarded(); },
        onAdFailedToShowFullScreenContent: (a, e) { a.dispose(); _loadRewarded(); },
      );
      await ad.show(onUserEarnedReward: (_, __) => onReward());
    } catch (_) {
      await fallback();
    }
  }
}
