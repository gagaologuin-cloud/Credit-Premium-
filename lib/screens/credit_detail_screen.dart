import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/credit_model.dart';
import '../services/alarm_service.dart';
import '../services/ads_service.dart';
import '../services/database_service.dart';
import '../services/premium_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'add_credit_screen.dart';

class CreditDetailScreen extends StatefulWidget {
  final Credit credit;
  const CreditDetailScreen({super.key, required this.credit});
  @override
  State<CreditDetailScreen> createState() => _CreditDetailScreenState();
}

class _CreditDetailScreenState extends State<CreditDetailScreen> {
  late Credit c = widget.credit;

  Future<void> _pay() async {
    final ctrl = TextEditingController();
    final amt = await showDialog<double>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Add payment'),
        content: TextField(controller: ctrl, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(prefixText: '₱ ')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, double.tryParse(ctrl.text.trim())), child: const Text('Save')),
        ],
      ),
    );
    if (amt == null || amt <= 0) return;
    c.paid += amt;
    c.payments.insert(0, {'date': DateTime.now().toIso8601String(), 'amount': amt});
    await DB.save(c);
    await AlarmService.schedule(c);
    AdsService.onUserAction();
    if (mounted) setState(() {});
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Delete this credit?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    await AlarmService.cancel(c.id);
    await DB.delete(c.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: PremiumService.changed,
        builder: (_, __, ___) => PremiumService.active ? const SizedBox.shrink() : const SafeArea(child: BannerAdWidget()),
      ),
      appBar: AppBar(title: Text(c.personName), actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => AddCreditScreen(credit: c)));
            if (mounted) setState(() {});
          },
        ),
        IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${c.type} • ${c.title}', style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 8),
            Text(money.format(c.remaining), style: const TextStyle(color: gold, fontSize: 32, fontWeight: FontWeight.w900)),
            Text('of ${money.format(c.total)} • paid ${money.format(c.paid)}', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 10),
            Text('Due ${DateFormat('MMM d, y • h:mm a').format(c.due)} • ${c.repeat}'),
            Text('Status: ${c.status}'),
            if (c.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(c.note, style: const TextStyle(color: Colors.white70))),
          ]),
        ),
        const SizedBox(height: 16),
        GoldButton('Add Payment', _pay),
        const SizedBox(height: 20),
        const Text('Payment history', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (c.payments.isEmpty) const Text('No payments yet', style: TextStyle(color: Colors.white54)),
        for (final p in c.payments)
          ListTile(
            leading: const Icon(Icons.check_circle, color: gold),
            title: Text(money.format((p['amount'] as num).toDouble())),
            subtitle: Text(DateFormat('MMM d, y • h:mm a').format(DateTime.parse(p['date'] as String))),
          ),
      ]),
    );
  }
}
