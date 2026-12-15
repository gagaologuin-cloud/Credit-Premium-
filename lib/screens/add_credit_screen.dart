import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../config/theme.dart';
import '../models/category_model.dart';
import '../models/credit_model.dart';
import '../services/alarm_service.dart';
import '../services/ads_service.dart';
import '../services/database_service.dart';
import '../services/premium_service.dart';

class AddCreditScreen extends StatefulWidget {
  final Credit? credit;
  const AddCreditScreen({super.key, this.credit});
  @override
  State<AddCreditScreen> createState() => _AddCreditScreenState();
}

class _AddCreditScreenState extends State<AddCreditScreen> {
  static const types = ['Utang Ko', 'Pinautang Ko', 'Credit Card', 'Hulugan', '5-6', 'Personal Loan'];
  static const repeats = ['One-time', 'Daily', 'Weekly', 'Monthly'];
  final _key = GlobalKey<FormState>();
  late final TextEditingController name, title, amount, note;
  late String type, repeat;
  late DateTime due;

  @override
  void initState() {
    super.initState();
    final c = widget.credit;
    name = TextEditingController(text: c?.personName ?? '');
    title = TextEditingController(text: c?.title ?? '');
    amount = TextEditingController(text: c == null ? '' : c.total.toString());
    note = TextEditingController(text: c?.note ?? '');
    type = c?.type ?? types.first;
    repeat = c?.repeat ?? repeats.first;
    due = c?.due ?? DateTime.now().add(const Duration(days: 1));
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: due, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) setState(() => due = DateTime(d.year, d.month, d.day, due.hour, due.minute));
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(due));
    if (t != null) setState(() => due = DateTime(due.year, due.month, due.day, t.hour, t.minute));
  }

  Widget _tile(String name, IconData icon, Color color, bool premium, bool selected, VoidCallback onTap) {
    final locked = premium && !PremiumService.active;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? gold : (locked ? gold.withOpacity(0.5) : Colors.white12), width: selected ? 2 : 1),
        ),
        child: Stack(children: [
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: locked ? color.withOpacity(0.5) : color, size: 28),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
              ),
            ]),
          ),
          if (locked) const Positioned(top: 6, right: 6, child: Icon(Icons.lock, size: 14, color: gold)),
        ]),
      ),
    );
  }

  /// Premium Locked dialog. Returns true when Premium is (now) active.
  Future<bool> _unlock([String text = 'This category is Premium. Watch a short ad to unlock all categories for 24 hours.']) async {
    if (PremiumService.active) return true;
    final watch = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Premium Locked'),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Maybe Later')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Watch Ad')),
        ],
      ),
    );
    if (watch != true || !mounted) return false;
    final done = Completer<bool>();
    await AdsService.showRewarded(context, () async {
      await PremiumService.grant24h();
      if (!done.isCompleted) done.complete(true);
    });
    final ok = await done.future.timeout(const Duration(minutes: 2), onTimeout: () => false);
    if (mounted) setState(() {});
    return ok;
  }

  Future<void> _tapCat(Cat c) async {
    if (c.premium && !await _unlock()) return;
    if (mounted) setState(() => type = c.name);
  }

  Future<void> _tapAddOwn() async {
    if (!await _unlock() || !mounted) return;
    final ctrl = TextEditingController();
    int icon = 0;
    int color = 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Add My Own Category'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(controller: ctrl, maxLength: 20, decoration: const InputDecoration(hintText: 'Category name')),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < CategoryStore.iconChoices.length; i++)
                  GestureDetector(
                    onTap: () => setD(() => icon = i),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: icon == i ? gold : Colors.white12, width: 2)),
                      child: Icon(CategoryStore.iconChoices[i], size: 20),
                    ),
                  ),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                for (var i = 0; i < CategoryStore.colorChoices.length; i++)
                  GestureDetector(
                    onTap: () => setD(() => color = i),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: CategoryStore.colorChoices[i], shape: BoxShape.circle, border: Border.all(color: color == i ? Colors.white : Colors.transparent, width: 3)),
                    ),
                  ),
              ]),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    final name = ctrl.text.trim();
    if (ok != true || name.isEmpty) return;
    await CategoryStore.addCustom(name, icon, CategoryStore.colorChoices[color]);
    if (mounted) setState(() => type = name);
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    try {
      if (widget.credit == null) {
        final active = DB.all().where((e) => e.status != 'Paid').length;
        if (active >= 5 && !PremiumService.active) {
          if (!await _unlock('Free limit: 5 active credits. Watch a short ad to unlock unlimited credits for 24 hours.')) return;
        }
      }
      final c = widget.credit ??
          Credit(id: const Uuid().v4(), personName: '', type: type, title: '', total: 0, due: due);
      c.personName = name.text.trim();
      c.title = title.text.trim();
      c.type = type;
      c.total = double.parse(amount.text.trim());
      c.repeat = repeat;
      c.due = due;
      c.note = note.text.trim();
      await DB.save(c);
      await AlarmService.schedule(c);
      AdsService.onUserAction();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    String? req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.credit == null ? 'Add Credit' : 'Edit Credit')),
      body: Form(
        key: _key,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(controller: name, validator: req, decoration: const InputDecoration(labelText: 'Person name')),
          const SizedBox(height: 12),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: [
              for (final c in [...CategoryStore.builtIn, ...CategoryStore.custom()])
                _tile(c.name, c.icon, c.color, c.premium, type == c.name, () => _tapCat(c)),
              _tile('+ Add My Own', Icons.add_circle_outline, gold, true, false, _tapAddOwn),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(controller: title, validator: req, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          TextFormField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) { final n = double.tryParse((v ?? '').trim()); return (n == null || n <= 0) ? 'Enter a valid amount' : null; },
            decoration: const InputDecoration(labelText: 'Total amount', prefixText: '₱ '),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.event, color: gold), label: Text(DateFormat('MMM d, y').format(due)))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: _pickTime, icon: const Icon(Icons.alarm, color: gold), label: Text(DateFormat('h:mm a').format(due)))),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: repeat, items: [for (final r in repeats) DropdownMenuItem(value: r, child: Text(r))], onChanged: (v) => setState(() => repeat = v ?? repeat), decoration: const InputDecoration(labelText: 'Repeat')),
          const SizedBox(height: 12),
          TextFormField(controller: note, maxLines: 3, decoration: const InputDecoration(labelText: 'Note (optional)')),
          const SizedBox(height: 20),
          GoldButton('Save', _save),
        ]),
      ),
    );
  }
}
