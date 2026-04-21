import 'package:cloud_firestore/cloud_firestore.dart';

class AutoModeConfig {
  final bool isEnabled;
  final double maxExtraCost;
  final double maxDelay;
  final String priorityTier;
  final DateTime updatedAt;

  AutoModeConfig({
    required this.isEnabled,
    required this.maxExtraCost,
    required this.maxDelay,
    required this.priorityTier,
    required this.updatedAt,
  });

  factory AutoModeConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null) {
      return AutoModeConfig.defaultConfig();
    }
    return AutoModeConfig(
      isEnabled: data['isEnabled'] as bool? ?? false,
      maxExtraCost: (data['maxExtraCost'] as num?)?.toDouble() ?? 500.0,
      maxDelay: (data['maxDelay'] as num?)?.toDouble() ?? 12.0,
      priorityTier: data['priorityTier'] as String? ?? 'Critical Only',
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isEnabled': isEnabled,
      'maxExtraCost': maxExtraCost,
      'maxDelay': maxDelay,
      'priorityTier': priorityTier,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AutoModeConfig copyWith({
    bool? isEnabled,
    double? maxExtraCost,
    double? maxDelay,
    String? priorityTier,
    DateTime? updatedAt,
  }) {
    return AutoModeConfig(
      isEnabled: isEnabled ?? this.isEnabled,
      maxExtraCost: maxExtraCost ?? this.maxExtraCost,
      maxDelay: maxDelay ?? this.maxDelay,
      priorityTier: priorityTier ?? this.priorityTier,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static AutoModeConfig defaultConfig() {
    return AutoModeConfig(
      isEnabled: false,
      maxExtraCost: 500.0,
      maxDelay: 12.0,
      priorityTier: 'Critical Only',
      updatedAt: DateTime.now(),
    );
  }
}
