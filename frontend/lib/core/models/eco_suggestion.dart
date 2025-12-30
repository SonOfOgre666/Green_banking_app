class EcoSuggestion {
  final String id;
  final String suggestionType;
  final String title;
  final String description;
  final String? categoryName;
  final double? potentialSavingG;
  final int priority;
  final bool isRead;
  final DateTime createdAt;

  EcoSuggestion({
    required this.id,
    required this.suggestionType,
    required this.title,
    required this.description,
    this.categoryName,
    this.potentialSavingG,
    required this.priority,
    required this.isRead,
    required this.createdAt,
  });

  factory EcoSuggestion.fromJson(Map<String, dynamic> json) {
    return EcoSuggestion(
      id: json['id'] as String,
      suggestionType: json['suggestionType'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      categoryName: json['categoryName'] as String?,
      potentialSavingG: _parseDouble(json['potentialSavingG']),
      priority: json['priority'] as int? ?? 0,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'suggestionType': suggestionType,
      'title': title,
      'description': description,
      'categoryName': categoryName,
      'potentialSavingG': potentialSavingG,
      'priority': priority,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  EcoSuggestion copyWith({
    String? id,
    String? suggestionType,
    String? title,
    String? description,
    String? categoryName,
    double? potentialSavingG,
    int? priority,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return EcoSuggestion(
      id: id ?? this.id,
      suggestionType: suggestionType ?? this.suggestionType,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryName: categoryName ?? this.categoryName,
      potentialSavingG: potentialSavingG ?? this.potentialSavingG,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
