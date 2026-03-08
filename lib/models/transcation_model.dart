class TransactionModel {
  final String id;
  final DateTime date;
  final double amount;
  final String type;
  final String category;
  final String method;
  final String? name;
  final String? paidTo;

  TransactionModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.category,
    required this.method,
    this.name,
    this.paidTo,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'type': type,
        'category': category,
        'method': method,
        'name': name,
        'paidTo': paidTo,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModel(
        id: map['id'] as String,
        date: DateTime.parse(map['date'] as String),
        amount: (map['amount'] as num).toDouble(),
        type: map['type'] as String,
        category: map['category'] as String,
        method: map['method'] as String,
        name: map['name'] as String?,
        paidTo: map['paidTo'] as String?,
      );

  TransactionModel copyWith({
    String? id,
    DateTime? date,
    double? amount,
    String? type,
    String? category,
    String? method,
    String? name,
    String? paidTo,
  }) =>
      TransactionModel(
        id: id ?? this.id,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        category: category ?? this.category,
        method: method ?? this.method,
        name: name ?? this.name,
        paidTo: paidTo ?? this.paidTo,
      );
}
