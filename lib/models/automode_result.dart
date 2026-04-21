class AutoModeResult {
  final int reroutedCount;
  final int flaggedCount;
  final double avgDelaySaved;
  final double extraCost;
  final List<String> flaggedShipmentIds;

  AutoModeResult({
    required this.reroutedCount,
    required this.flaggedCount,
    required this.avgDelaySaved,
    required this.extraCost,
    required this.flaggedShipmentIds,
  });

  factory AutoModeResult.fromJson(Map<String, dynamic> json) {
    return AutoModeResult(
      reroutedCount: json['reroutedCount'] as int? ?? 0,
      flaggedCount: json['flaggedCount'] as int? ?? 0,
      avgDelaySaved: (json['avgDelaySaved'] as num?)?.toDouble() ?? 0.0,
      extraCost: (json['extraCost'] as num?)?.toDouble() ?? 0.0,
      flaggedShipmentIds: (json['flaggedShipmentIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
