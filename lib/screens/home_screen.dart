import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../services/database_service.dart';
import '../services/export_service.dart';
import '../widgets/credit_card.dart';
import '../widgets/premium_bar.dart';
import 'credit_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String q = '';
  String filter = 'All';
  bool byAmount = false;

  Widget _stat(String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w800)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: DB.tick,
        builder: (context, _, __) {
          final all = DB.all();
          final total = all.fold<double>(0, (s, e) => s + e.total);
          final paid = all.fold<double>(0, (s, e) => s + e.paid);
          final open = all.where((e) => e.status != 'Paid').toList();
          final next = open.isEmpty ? '—' : DateFormat('MMM d').format(open.first.due);
          final list = all.where((e) =>
              (filter == 'All' || e.status == filter) &&
              (q.isEmpty || e.personName.toLowerCase().contains(q) || e.title.toLowerCase().contains(q))).toList();
          if (byAmount) list.sort((a, b) => b.remaining.compareTo(a.remaining));
          return ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              const Expanded(child: Text('Credit Premium', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold))),
              IconButton(tooltip: 'Export', icon: const Icon(Icons.ios_share, color: gold), onPressed: () => ExportService.showMenu(context)),
            ]),
            const SizedBox(height: 8),
            const PremiumBar(),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFF1D77A), gold, Color(0xFFA8851F)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: gold.withOpacity(0.25), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: Column(children: [
                Row(children: [_stat('Total Utang', money.format(total)), _stat('Total Paid', money.format(paid))]),
                const SizedBox(height: 14),
                Row(children: [_stat('Remaining', money.format(total > paid ? total - paid : 0)), _stat('Next Due', next)]),
              ]),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => q = v.toLowerCase()),
              decoration: const InputDecoration(hintText: 'Search name or title', prefixIcon: Icon(Icons.search)),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              for (final f in ['All', 'Pending', 'Paid', 'Overdue'])
                ChoiceChip(label: Text(f), selected: filter == f, selectedColor: gold, labelStyle: TextStyle(color: filter == f ? Colors.black : Colors.white), onSelected: (_) => setState(() => filter = f)),
              FilterChip(label: Text(byAmount ? 'Sort: Amount' : 'Sort: Due date'), onSelected: (_) => setState(() => byAmount = !byAmount)),
            ]),
            const SizedBox(height: 14),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 50),
                child: Column(children: [
                  Icon(Icons.account_balance_wallet_outlined, size: 72, color: Colors.white24),
                  SizedBox(height: 12),
                  Text('No credits yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('Tap + Add to track your first utang', style: TextStyle(color: Colors.white54)),
                ]),
              ),
            for (final c in list)
              CreditCard(c, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreditDetailScreen(credit: c)))),
          ]);
        },
      ),
    );
  }
}
