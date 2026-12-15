import 'dart:async';
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../screens/premium_screen.dart';
import '../services/premium_service.dart';

class PremiumBar extends StatefulWidget {
  const PremiumBar({super.key});
  @override
  State<PremiumBar> createState() => _PremiumBarState();
}

class _PremiumBarState extends State<PremiumBar> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 30), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PremiumService.changed,
      builder: (context, _, __) {
        final e = PremiumService.expiry;
        if (PremiumService.active && e != null) {
          final d = e.difference(DateTime.now());
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFF1D77A), gold, Color(0xFFA8851F)]),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(children: [
              const Icon(Icons.workspace_premium, color: Colors.black, size: 20),
              const SizedBox(width: 8),
              const Text('PREMIUM', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
              const Spacer(),
              Text('${d.inHours}h ${d.inMinutes % 60}m left', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
            ]),
          );
        }
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: gold), padding: const EdgeInsets.symmetric(vertical: 12)),
            icon: const Icon(Icons.workspace_premium, color: gold),
            label: const Text('UPGRADE TO PREMIUM', style: TextStyle(color: gold, fontWeight: FontWeight.w800)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(), body: const PremiumScreen()))),
          ),
        );
      },
    );
  }
}
