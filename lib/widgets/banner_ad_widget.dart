import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ads_service.dart';

/// Adaptive banner: sized to the screen width, which usually earns more than a fixed 320x50.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});
  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    try {
      final w = MediaQuery.of(context).size.width.truncate();
      final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w);
      if (!mounted) return;
      _ad = BannerAd(
        adUnitId: AdsService.bannerId,
        size: size ?? AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) { if (mounted) setState(() => _loaded = true); },
          onAdFailedToLoad: (ad, e) { ad.dispose(); _ad = null; },
        ),
      )..load();
    } catch (_) {}
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (AdsService.useTestAds)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          color: Colors.yellow,
          child: const Text('TEST ADS', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
        ),
      SizedBox(height: ad.size.height.toDouble(), width: ad.size.width.toDouble(), child: AdWidget(ad: ad)),
    ]);
  }
}
