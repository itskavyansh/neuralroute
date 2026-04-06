import 'package:cloud_firestore/cloud_firestore.dart';

class ShipmentModel {
  final String id;
  final String origin;
  final String destination;
  final double riskScore;
  final String status;
  final String geminiExplanation;
  final double weatherRisk;
  final double portCongestion;
  final double supplierRating;

  const ShipmentModel({
    required this.id,
    required this.origin,
    required this.destination,
    required this.riskScore,
    required this.status,
    required this.geminiExplanation,
    required this.weatherRisk,
    required this.portCongestion,
    required this.supplierRating,
  });

  factory ShipmentModel.fromFirestore(DocumentSnapshot doc) {
    return ShipmentModel.fromMap(doc.data() as Map<String, dynamic>?, doc.id);
  }

  factory ShipmentModel.fromMap(Map<String, dynamic>? map, String documentId) {
    if (map == null) {
      return ShipmentModel(
        id: documentId,
        origin: 'Unknown',
        destination: 'Unknown',
        riskScore: 0.0,
        status: 'Unknown',
        geminiExplanation: 'No data available.',
        weatherRisk: 0.0,
        portCongestion: 0.0,
        supplierRating: 0.0,
      );
    }

    try {
      double convertRisk(String? value) {
        switch (value) {
          case 'High':
            return 90;
          case 'Medium':
            return 60;
          case 'Low':
            return 30;
          default:
            return 0;
        }
      }

      final model = ShipmentModel(
        id: map['ShipmentID']?.toString() ?? documentId,
        origin: map['Origin']?.toString() ?? 'Unknown',
        destination: map['Destination']?.toString() ?? 'Unknown',
        riskScore: (map['RiskScore'] as num?)?.toDouble() ?? 0.0,
        status: map['Status']?.toString() ?? 'Unknown',
        geminiExplanation: map['geminiExplanation']?.toString() ?? '',

        // 🔥 STRING → NUMBER conversion
        weatherRisk: convertRisk(map['WeatherRisk']?.toString()),
        portCongestion: convertRisk(map['PortCongestion']?.toString()),

        supplierRating: (map['SupplierRating'] as num?)?.toDouble() ?? 0.0,
      );

      return model;
    } catch (e) {
      print("ERROR parsing $documentId: $e");

      return ShipmentModel(
        id: documentId,
        origin: 'Error Parsing',
        destination: 'Error Parsing',
        riskScore: 0.0,
        status: 'Error',
        geminiExplanation: 'Error parsing data',
        weatherRisk: 0.0,
        portCongestion: 0.0,
        supplierRating: 0.0,
      );
    }
  }
}
