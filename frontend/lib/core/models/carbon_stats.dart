class CarbonStats {
  final String userId;
  final double totalCarbon;
  final double monthlyCarbon;
  final double carbonBudget;
  final double carbonPercentage;
  final int ecoScore;

  CarbonStats({
    required this.userId,
    required this.totalCarbon,
    required this.monthlyCarbon,
    required this.carbonBudget,
    required this.carbonPercentage,
    required this.ecoScore,
  });

  factory CarbonStats.fromJson(Map<String, dynamic> json) {
    return CarbonStats(
      userId: json['userId'] as String,
      totalCarbon: _parseDouble(json['totalCarbon']),
      monthlyCarbon: _parseDouble(json['monthlyCarbon']),
      carbonBudget: _parseDouble(json['carbonBudget']),
      carbonPercentage: _parseDouble(json['carbonPercentage']),
      ecoScore: json['ecoScore'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'totalCarbon': totalCarbon,
      'monthlyCarbon': monthlyCarbon,
      'carbonBudget': carbonBudget,
      'carbonPercentage': carbonPercentage,
      'ecoScore': ecoScore,
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  bool get isOverBudget => monthlyCarbon > carbonBudget;

  double get remainingBudget => carbonBudget - monthlyCarbon;

  String get budgetStatus {
    if (carbonPercentage <= 50) return 'Excellent';
    if (carbonPercentage <= 80) return 'Modéré';
    if (carbonPercentage < 100) return 'Attention';
    return 'Dépassé';
  }
}
