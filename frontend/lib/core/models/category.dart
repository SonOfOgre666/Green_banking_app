class EmissionFactor {
  final String id;
  final Category category;
  final double factorValue;
  final String unit;
  final String? source;
  final String effectiveDate;
  final String? endDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  EmissionFactor({
    required this.id,
    required this.category,
    required this.factorValue,
    required this.unit,
    this.source,
    required this.effectiveDate,
    this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EmissionFactor.fromJson(Map<String, dynamic> json) {
    return EmissionFactor(
      id: json['id'],
      category: Category.fromJson(json['category']),
      factorValue: (json['factorValue'] as num).toDouble(),
      unit: json['unit'],
      source: json['source'],
      effectiveDate: json['effectiveDate'],
      endDate: json['endDate'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.toJson(),
      'factorValue': factorValue,
      'unit': unit,
      'source': source,
      'effectiveDate': effectiveDate,
      'endDate': endDate,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class Category {
  final String id;
  final String name;
  final String? nameFr;
  final String? description;
  final String? icon;
  final String? color;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    this.nameFr,
    this.description,
    this.icon,
    this.color,
    required this.createdAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      nameFr: json['nameFr'],
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameFr': nameFr,
      'description': description,
      'icon': icon,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}