import 'package:flutter/material.dart';
import '../models/shipment_model.dart';
import 'shipment_detail_sheet.dart';

class ShipmentCard extends StatelessWidget {
  final ShipmentModel shipment;

  const ShipmentCard({
    Key? key,
    required this.shipment,
  }) : super(key: key);

  Color _getRiskColor(double score) {
    if (score < 40) return Colors.green;
    if (score <= 70) return Colors.amber;
    return Colors.red;
  }

  String _getRiskLabel(double score) {
    if (score < 40) return 'LOW';
    if (score <= 70) return 'MEDIUM';
    return 'HIGH';
  }

  void _showDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Making transparent for custom rounded corners in sheet
      builder: (context) {
        return ShipmentDetailSheet(shipment: shipment);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final riskColor = _getRiskColor(shipment.riskScore);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        onTap: () => _showDetailSheet(context),
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shipment.id,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${shipment.origin} → ${shipment.destination}',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Text(
                  _getRiskLabel(shipment.riskScore),
                  style: TextStyle(
                    color: riskColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
