class Payment {
  final DateTime date;
  final double amount;
  Payment(this.date, this.amount);
  factory Payment.fromMap(Map<String, dynamic> m) =>
      Payment(DateTime.parse(m['date'] as String), (m['amount'] as num).toDouble());
}
