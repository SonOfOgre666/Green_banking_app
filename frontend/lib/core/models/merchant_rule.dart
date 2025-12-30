class MerchantRule {
  final String id;
  final String merchantPattern;
  final String? categoryName;
  final int priority;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  MerchantRule({
    required this.id,
    required this.merchantPattern,
    this.categoryName,
    required this.priority,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MerchantRule.fromJson(Map<String, dynamic> json) {
    return MerchantRule(
      id: json['id'],
      merchantPattern: json['merchantPattern'],
      categoryName: json['categoryName'],
      priority: json['priority'],
      isActive: json['isActive'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchantPattern': merchantPattern,
      'categoryName': categoryName,
      'priority': priority,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}