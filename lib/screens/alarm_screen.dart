import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/credit_model.dart';
import '../services/alarm_service.dart';
import '../services/ads_service.dart';
import '../services/database_service.dart';

class AlarmScreen extends StatefulWidget {
  final String creditId;
  const AlarmScreen({super.key, required this.creditId});
  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  Credit? c;

  @override
  void initState() {
    super.initState();
    c = DB.all().where((e) => e.id == widget.creditId).firstOrNull;
    AlarmService.playRing();
    HapticFeedback.vibrate();
  }

  @override
  void dispose() {
    AlarmService.stopRing();
    super.dispose();
  }

  Future<void> _paid() async {
    final x = c;
    if (x != null) {
      final rem = x.remaining;
      x.paid = x.total;
      if (rem > 0) x.payments.insert(0, {'date': DateTime.now().toIso8601String(), 'amount': rem});
      await DB.save(x);
    }
    await AlarmService.cancel(widget.creditId);
    AdsService.onUserAction();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _snooze(int m) async {
    final x = c;
    if (x != null) await AlarmService.snooze(x, m);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _stop() async {
    await AlarmService.stopRing();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final x = c;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.alarm, size: 90, color: gold),
            const SizedBox(height: 20),
            const Text('DUE NOW!', style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text(x?.personName ?? 'Payment due', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            if (x != null) ...[
              Text(money.format(x.remaining), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: gold)),
              Text('Due ${DateFormat('MMM d, y • h:mm a').format(x.due)}', style: const TextStyle(color: Colors.white60)),
            ],
            const SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final m in [5, 10, 15])
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: OutlinedButton(onPressed: () => _snooze(m), child: Text('Snooze $m min')),
                ),
            ]),
            const SizedBox(height: 16),
            GoldButton('MARK AS PAID', _paid),
            TextButton(onPressed: _stop, child: const Text('STOP', style: TextStyle(color: Colors.redAccent, fontSize: 16))),
          ]),
        ),
      ),
    );
  }
}
