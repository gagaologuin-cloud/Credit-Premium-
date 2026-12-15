class Credit {
  String id, personName, type, title, note, repeat;
  double total, paid;
  DateTime due, createdAt;
  List<Map<String, dynamic>> payments;

  Credit({
    required this.id,
    required this.personName,
    required this.type,
    required this.title,
    required this.total,
    required this.due,
    this.paid = 0,
    this.repeat = 'One-time',
    this.note = '',
    DateTime? createdAt,
    List<Map<String, dynamic>>? payments,
  })  : createdAt = createdAt ?? DateTime.now(),
        payments = payments ?? [];

  double get remaining => total > paid ? total - paid : 0.0;
  String get status => paid >= total ? 'Paid' : (due.isBefore(DateTime.now()) ? 'Overdue' : 'Pending');

  Map<String, dynamic> toMap() => {
        'id': id, 'personName': personName, 'type': type, 'title': title, 'note': note,
        'repeat': repeat, 'total': total, 'paid': paid, 'due': due.toIso8601String(),
        'createdAt': createdAt.toIso8601String(), 'payments': payments,
      };

  factory Credit.fromMap(Map<String, dynamic> m) => Credit(
        id: m['id'] as String,
        personName: m['personName'] as String,
        type: m['type'] as String,
        title: m['title'] as String,
        note: (m['note'] ?? '') as String,
        repeat: (m['repeat'] ?? 'One-time') as String,
        total: (m['total'] as num).toDouble(),
        paid: (m['paid'] as num).toDouble(),
        due: DateTime.parse(m['due'] as String),
        createdAt: DateTime.parse(m['createdAt'] as String),
        payments: ((m['payments'] ?? []) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      );
}
