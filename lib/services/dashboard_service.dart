import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dashboard_models.dart';

class DashboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<String> getAiSummary() {
    try {
      return _firestore
          .collection('system')
          .doc('ai_summary')
          .snapshots()
          .map((snapshot) {
        if (!snapshot.exists || snapshot.data() == null) {
          return ''; // Will be caught and replaced by UI fallback
        }
        return snapshot.data()?['summaryText'] as String? ?? '';
      }).handleError((error) {
        return '';
      });
    } catch (e) {
      return Stream.value('');
    }
  }

  Stream<List<ShipmentRisk>> getTopRisks() {
    try {
      return _firestore
          .collection('shipments')
          .orderBy('riskScore', descending: true)
          .limit(5)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isEmpty) return <ShipmentRisk>[];
        return snapshot.docs.map((doc) {
          return ShipmentRisk.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();
      }).handleError((error) {
        return <ShipmentRisk>[];
      });
    } catch (e) {
      return Stream.value(<ShipmentRisk>[]);
    }
  }
}
