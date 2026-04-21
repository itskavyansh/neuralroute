import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/automode_config.dart';
import '../models/shipment_model.dart';

class AutoModeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<AutoModeConfig> listenConfig() {
    return _firestore
        .collection('system')
        .doc('automode_config')
        .snapshots()
        .map((doc) => AutoModeConfig.fromMap(doc.data()));
  }

  Future<void> updateConfig(AutoModeConfig config) async {
    final updatedConfig = config.copyWith(updatedAt: DateTime.now());
    await _firestore
        .collection('system')
        .doc('automode_config')
        .set(updatedConfig.toMap(), SetOptions(merge: true));
  }

  Stream<List<ShipmentModel>> getReroutedShipmentsStream() {
    return _firestore
        .collection('shipments')
        .where('status', isEqualTo: 'REROUTED')
        .snapshots()
        .map((QuerySnapshot snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;
        return ShipmentModel.fromMap(data, doc.id);
      }).toList();
    });
  }
}
