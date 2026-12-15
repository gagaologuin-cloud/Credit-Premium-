import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../config/theme.dart';
import 'ads_service.dart';
import 'database_service.dart';
import 'premium_service.dart';

class ExportService {
  static final NumberFormat _n = NumberFormat('#,##0.00');
  static final DateFormat _d = DateFormat('yyyy-MM-dd HH:mm');

  static void _snack(BuildContext ctx, String m) {
    if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(m)));
  }

  /// Export is Premium: free users can watch a rewarded ad to unlock 24h.
  static Future<bool> _gate(BuildContext ctx) async {
    if (PremiumService.active) return true;
    final watch = await showDialog<bool>(
      context: ctx,
      builder: (d) => AlertDialog(
        title: const Text('Export is Premium'),
        content: const Text('Watch a rewarded ad to unlock export for 24 hours.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Watch Ad')),
        ],
      ),
    );
    if (watch != true || !ctx.mounted) return false;
    final done = Completer<bool>();
    await AdsService.showRewarded(ctx, () async {
      await PremiumService.grant24h();
      if (!done.isCompleted) done.complete(true);
    });
    return done.future.timeout(const Duration(minutes: 2), onTimeout: () => false);
  }

  static Future<void> showMenu(BuildContext ctx) async {
    await showModalBottomSheet<void>(
      context: ctx,
      backgroundColor: panel,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.picture_as_pdf, color: gold), title: const Text('Export PDF report'), onTap: () { Navigator.pop(s); exportPDF(ctx); }),
          ListTile(leading: const Icon(Icons.table_chart, color: gold), title: const Text('Export CSV'), onTap: () { Navigator.pop(s); exportCSV(ctx); }),
        ]),
      ),
    );
  }

  static Future<void> exportPDF(BuildContext ctx) async {
    if (!await _gate(ctx)) return;
    try {
      final list = DB.all();
      final total = list.fold<double>(0, (s, e) => s + e.total);
      final paid = list.fold<double>(0, (s, e) => s + e.paid);
      final gl = PdfColor.fromInt(0xFFD4AF37);
      final doc = pw.Document();
      doc.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (c) => [
          pw.Container(
            width: double.infinity,
            color: gl,
            padding: const pw.EdgeInsets.all(14),
            child: pw.Text('Credit Premium Report', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Date: ${DateFormat('MMM d, y').format(DateTime.now())}'),
          pw.Text('Total Utang: PHP ${_n.format(total)}'),
          pw.Text('Total Paid: PHP ${_n.format(paid)}'),
          pw.Text('Remaining: PHP ${_n.format(total > paid ? total - paid : 0)}'),
          pw.SizedBox(height: 12),
          if (list.isEmpty)
            pw.Text('No credits recorded.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Person', 'Title', 'Total', 'Paid', 'Remaining', 'Due Date', 'Status'],
              data: [
                for (final e in list)
                  [e.personName, e.title, _n.format(e.total), _n.format(e.paid), _n.format(e.remaining), _d.format(e.due), e.status],
              ],
              headerDecoration: pw.BoxDecoration(color: gl),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignment: pw.Alignment.centerLeft,
            ),
        ],
      ));
      final bytes = await doc.save();
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/credit_premium_report.pdf');
      await f.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(f.path)], text: 'Credit Premium Report');
      AdsService.onUserAction();
    } catch (_) {
      _snack(ctx, 'Could not create PDF. Please try again.');
    }
  }

  static String _q(String s) => '"${s.replaceAll('"', '""')}"';

  static Future<void> exportCSV(BuildContext ctx) async {
    if (!await _gate(ctx)) return;
    try {
      final b = StringBuffer('Person,Type,Title,Total,Paid,Remaining,Due,Repeat,Status,Note\n');
      for (final e in DB.all()) {
        b.writeln([_q(e.personName), _q(e.type), _q(e.title), e.total, e.paid, e.remaining, _d.format(e.due), e.repeat, e.status, _q(e.note)].join(','));
      }
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/credit_premium.csv');
      await f.writeAsString(b.toString());
      // Share sheet lets the user save to Downloads/Drive without storage permission.
      await Share.shareXFiles([XFile(f.path)], text: 'Credit Premium CSV');
      AdsService.onUserAction();
    } catch (_) {
      _snack(ctx, 'Could not create CSV. Please try again.');
    }
  }
}
