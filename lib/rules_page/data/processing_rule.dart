// models/processing_rule.dart
class ProcessingRule {
  final int? id;
  final String rule;
  final String description;
  final bool isActive;
  final double execOrder;

  ProcessingRule({
    required this.rule,
    required this.description,
    required this.isActive,
    required this.execOrder,
    this.id,
  });

  factory ProcessingRule.fromJson(Map<String, dynamic> json) {
    return ProcessingRule(
      id: json['id'] ?? '',
      rule: json['rule'] ?? '',
      description: json['description'] ?? '',
      isActive: json['isActive'] ?? false,
      execOrder: (json['execOrder'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rule': rule,
      'description': description,
      'isActive': isActive,
      'execOrder': execOrder,
    };
  }

  ProcessingRule copyWith({
    int? id,
    String? rule,
    String? description,
    bool? isActive,
    double? execOrder,
  }) {
    return ProcessingRule(
      id: id ?? this.id,
      rule: rule ?? this.rule,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      execOrder: execOrder ?? this.execOrder,
    );
  }

  @override
  String toString() {
    return 'ProcessingRule(rule: $rule, description: $description, isActive: $isActive, execOrder: $execOrder)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProcessingRule &&
        other.rule == rule &&
        other.description == description &&
        other.isActive == isActive &&
        other.execOrder == execOrder;
  }

  @override
  int get hashCode {
    return Object.hash(rule, description, isActive, execOrder);
  }
}