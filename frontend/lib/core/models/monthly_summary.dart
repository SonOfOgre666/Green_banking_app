class MonthlySummary {
  final String userId;
  final int year;
  final int month;
  final double totalCarbon;
  final double totalAmount;
  final int transactionCount;
  final double averageCarbonPerTransaction;

  MonthlySummary({
    required this.userId,
    required this.year,
    required this.month,
    required this.totalCarbon,
    required this.totalAmount,
    required this.transactionCount,
    required this.averageCarbonPerTransaction,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    return MonthlySummary(
      userId: json['userId'],
      year: json['year'],
      month: json['month'],
      totalCarbon: (json['totalCarbon'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      transactionCount: json['transactionCount'],
      averageCarbonPerTransaction: (json['averageCarbonPerTransaction'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'year': year,
      'month': month,
      'totalCarbon': totalCarbon,
      'totalAmount': totalAmount,
      'transactionCount': transactionCount,
      'averageCarbonPerTransaction': averageCarbonPerTransaction,
    };
  }
}