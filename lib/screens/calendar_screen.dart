import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../config/theme.dart';
import '../models/credit_model.dart';
import '../services/database_service.dart';
import 'credit_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime _selected = DateTime.now();

  Future<void> _pickMonthYear() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _focused,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (d != null) setState(() { _focused = d; _selected = d; });
  }

  Color _col(String s) => s == 'Paid' ? Colors.greenAccent : (s == 'Overdue' ? Colors.redAccent : gold);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: DB.tick,
        builder: (context, _, __) {
          final all = DB.all();
          List<Credit> on(DateTime d) => all.where((c) => isSameDay(c.due, d)).toList();
          final items = on(_selected);
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(children: [
                const Expanded(child: Text('Calendar', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gold))),
                TextButton.icon(onPressed: _pickMonthYear, icon: const Icon(Icons.calendar_month, color: gold), label: const Text('Month / Year')),
              ]),
            ),
            TableCalendar<Credit>(
              firstDay: DateTime(2020),
              lastDay: DateTime(2100),
              focusedDay: _focused,
              selectedDayPredicate: (d) => isSameDay(d, _selected),
              eventLoader: on,
              onDaySelected: (s, f) => setState(() { _selected = s; _focused = f; }),
              onPageChanged: (f) => _focused = f,
              headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(color: gold.withOpacity(0.3), shape: BoxShape.circle),
                selectedDecoration: const BoxDecoration(color: gold, shape: BoxShape.circle),
                selectedTextStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                markerDecoration: const BoxDecoration(color: gold, shape: BoxShape.circle),
              ),
            ),
            const Divider(color: Colors.white12),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('No dues on this day', style: TextStyle(color: Colors.white54)))
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      for (final c in items)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            title: Text(c.personName, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${c.title} • Total ${money.format(c.total)}'),
                            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(money.format(c.remaining), style: const TextStyle(color: gold, fontWeight: FontWeight.w800)),
                              Text(c.status, style: TextStyle(color: _col(c.status), fontSize: 12, fontWeight: FontWeight.w700)),
                            ]),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreditDetailScreen(credit: c))),
                          ),
                        ),
                    ]),
            ),
          ]);
        },
      ),
    );
  }
}
