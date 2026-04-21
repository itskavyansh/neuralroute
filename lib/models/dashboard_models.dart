class ShipmentRisk {
  final String id;
  final String description;
  final int riskScore;

  const ShipmentRisk({
    required this.id,
    required this.description,
    required this.riskScore,
  });

  factory ShipmentRisk.fromMap(Map<String, dynamic> data, String documentId) {
    return ShipmentRisk(
      id: documentId,
      description: data['description'] as String? ?? 'Pending Review',
      riskScore: (data['riskScore'] as num?)?.toInt() ?? 0,
    );
  }
}
