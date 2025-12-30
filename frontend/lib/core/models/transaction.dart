class Transaction {
  final String id;
  final double amount;
  final String currency;
  final String category;
  final String? merchantName;
  final String? description;
  final double carbonFootprint;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;

  Transaction({
    required this.id,
    required this.amount,
    required this.currency,
    required this.category,
    this.merchantName,
    this.description,
    required this.carbonFootprint,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      amount: _parseDouble(json['amount']),
      currency: json['currency'] as String,
      category: json['category'] as String,
      merchantName: json['merchantName'] as String?,
      description: json['description'] as String?,
      carbonFootprint: _parseDouble(json['carbonFootprint']),
      date: DateTime.parse(json['date'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'currency': currency,
      'category': category,
      'merchantName': merchantName,
      'description': description,
      'carbonFootprint': carbonFootprint,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userId': userId,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Transaction copyWith({
    String? id,
    double? amount,
    String? currency,
    String? category,
    String? merchantName,
    String? description,
    double? carbonFootprint,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      merchantName: merchantName ?? this.merchantName,
      description: description ?? this.description,
      carbonFootprint: carbonFootprint ?? this.carbonFootprint,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }
}
