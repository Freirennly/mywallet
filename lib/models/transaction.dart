// Model untuk menyimpan data transaksi
enum TransactionType { income, expense }

class Transaction {
  int? id; // Untuk SQLite auto-increment
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final TransactionType type;
  final String? description;
  final String paymentMethod;
  final String? receiptImage;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
    this.description,
    required this.paymentMethod,
    this.receiptImage,
  });

  // Convert Transaction to Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'type': type == TransactionType.income ? 'income' : 'expense',
      'description': description,
      'paymentMethod': paymentMethod,
      'receiptImage': receiptImage,
    };
  }

  // Convert Map dari SQLite ke Transaction
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      type: map['type'] == 'income' 
          ? TransactionType.income 
          : TransactionType.expense,
      description: map['description'],
      paymentMethod: map['paymentMethod'],
      receiptImage: map['receiptImage'],
    );
  }

  // Copy dengan perubahan
  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    TransactionType? type,
    String? description,
    String? paymentMethod,
    String? receiptImage,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      type: type ?? this.type,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      receiptImage: receiptImage ?? this.receiptImage,
    );
  }
}