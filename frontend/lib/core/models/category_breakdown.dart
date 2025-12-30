class CategoryBreakdown {
  final String category;
  final double totalCarbon;
  final double totalAmount;
  final int transactionCount;
  final double percentage;

  CategoryBreakdown({
    required this.category,
    required this.totalCarbon,
    required this.totalAmount,
    required this.transactionCount,
    required this.percentage,
  });

  factory CategoryBreakdown.fromJson(Map<String, dynamic> json) {
    return CategoryBreakdown(
      category: json['category'] as String,
      totalCarbon: _parseDouble(json['totalCarbon']),
      totalAmount: _parseDouble(json['totalAmount']),
      transactionCount: json['transactionCount'] as int? ?? 0,
      percentage: _parseDouble(json['percentage']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'totalCarbon': totalCarbon,
      'totalAmount': totalAmount,
      'transactionCount': transactionCount,
      'percentage': percentage,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
