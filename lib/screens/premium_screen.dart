import 'dart:async';
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../services/ads_service.dart';
import '../services/export_service.dart';
import '../services/premium_service.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});
  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  String _left() {
    final e = PremiumService.expiry;
    if (e == null) return '';
    final d = e.difference(DateTime.now());
    if (d.isNegative) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final on = PremiumService.active;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Premium', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold)),
        if (AdsService.useTestAds) const Text('TEST ADS', style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(0.4))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final b in ['Unlock All Categories', 'Unlimited Credits', 'No Banner', 'Custom Category', 'PDF Export', 'Custom Alarm Tunes'])
              Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, color: gold, size: 20), const SizedBox(width: 10), Text(b)])),
          ]),
        ),
        const SizedBox(height: 16),
        if (on)
          Center(child: Column(children: [
            const Text('Premium active', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w800, fontSize: 18)),
            Text(_left(), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: gold)),
          ])),
        const SizedBox(height: 16),
        GoldButton(on ? 'Extend 24h (Watch Test Ad)' : 'Watch Ad to Unlock Premium for 24 Hours', () => AdsService.showRewarded(context, PremiumService.grant24h)),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => ExportService.showMenu(context), icon: const Icon(Icons.ios_share, color: gold), label: const Text('Export report (PDF / CSV)')),
      ]),
    );
  }
}
