class Expense {
  final String id;
  final String title;
  final double amount;
  final String category;
  final String date;
  final int createdAt;

  Expense({
    String? id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    int? createdAt,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt =
            createdAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category,
    'date': date,
    'createdAt': createdAt,
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString(),
    title: json['title'] ?? '',
    amount: (json['amount'] ?? 0).toDouble(),
    category: json['category'] ?? '',
    date: json['date'] ?? '',
    createdAt: json['createdAt'] ?? 0,
  );

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    String? date,
    int? createdAt,
  }) =>
      Expense(
        id: id ?? this.id,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        date: date ?? this.date,
        createdAt: createdAt ?? this.createdAt,
      );
}