class CarbonReport {
  final String id;
  final String userId;
  final String reportMonth;
  final double totalCarbonG;
  final int year;
  final int month;
  final double totalCarbon;
  final double totalAmount;
  final int transactionCount;
  final List<TopCategory> topCategories;
  final String? recommendations;
  final DateTime createdAt;

  CarbonReport({
    required this.id,
    required this.userId,
    required this.reportMonth,
    required this.totalCarbonG,
    required this.year,
    required this.month,
    required this.totalCarbon,
    required this.totalAmount,
    required this.transactionCount,
    required this.topCategories,
    this.recommendations,
    required this.createdAt,
  });

  factory CarbonReport.fromJson(Map<String, dynamic> json) {
    return CarbonReport(
      id: json['id'] as String,
      userId: json['userId'] as String,
      reportMonth: json['reportMonth'] as String,
      totalCarbonG: _parseDouble(json['totalCarbonG']),
      year: json['year'] as int? ?? 0,
      month: json['month'] as int? ?? 0,
      totalCarbon: _parseDouble(json['totalCarbon']),
      totalAmount: _parseDouble(json['totalAmount']),
      transactionCount: json['transactionCount'] as int? ?? 0,
      topCategories: (json['topCategories'] as List?)
              ?.map((e) => TopCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recommendations: json['recommendations'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'reportMonth': reportMonth,
      'totalCarbonG': totalCarbonG,
      'year': year,
      'month': month,
      'totalCarbon': totalCarbon,
      'totalAmount': totalAmount,
      'transactionCount': transactionCount,
      'topCategories': topCategories.map((e) => e.toJson()).toList(),
      'recommendations': recommendations,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class TopCategory {
  final String category;
  final double amount;
  final double carbon;

  TopCategory({
    required this.category,
    required this.amount,
    required this.carbon,
  });

  factory TopCategory.fromJson(Map<String, dynamic> json) {
    return TopCategory(
      category: json['category'] as String,
      amount: _parseDouble(json['amount']),
      carbon: _parseDouble(json['carbon']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'amount': amount,
      'carbon': carbon,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
