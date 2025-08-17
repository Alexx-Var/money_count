class TransactionEntry {
  final int? id;
  final DateTime date;
  final String type; // 'income' | 'expense'
  final String category;
  final int amount; // в рублях
  final String description;

  TransactionEntry({
    this.id,
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    required this.description,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.millisecondsSinceEpoch,
        'type': type,
        'category': category,
        'amount': amount,
        'description': description,
      };

  factory TransactionEntry.fromMap(Map<String, dynamic> map) => TransactionEntry(
        id: map['id'] as int?,
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        type: map['type'] as String,
        category: map['category'] as String,
        amount: map['amount'] as int,
        description: map['description'] as String,
      );
}
