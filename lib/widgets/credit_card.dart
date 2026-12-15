import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/credit_model.dart';

class CreditCard extends StatelessWidget {
  final Credit c;
  final VoidCallback onTap;
  const CreditCard(this.c, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = c.status;
    final col = s == 'Paid' ? Colors.greenAccent : (s == 'Overdue' ? Colors.redAccent : gold);
    final pct = c.total <= 0 ? 0.0 : (c.paid / c.total).clamp(0.0, 1.0).toDouble();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: col.withOpacity(0.25)),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(c.personName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: Text(s, style: TextStyle(color: col, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 4),
          Text('${c.type} • ${c.title}', style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: pct, minHeight: 6, color: gold, backgroundColor: Colors.white12, borderRadius: BorderRadius.circular(6)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(money.format(c.remaining), style: const TextStyle(color: gold, fontWeight: FontWeight.w800, fontSize: 18)),
            Text(DateFormat('MMM d, y • h:mm a').format(c.due), style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
        ]),
      ),
    );
  }
}
