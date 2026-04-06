import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shipment_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ShipmentModel>> getShipmentsStream() {
    print('DEBUG: Setting up firestore stream for collection "shipments"');
    
    return _firestore
        .collection('shipments')
        .snapshots()
        .map((QuerySnapshot snapshot) {
      print('DEBUG: Received new Firestore snapshot');
      print('DEBUG: snapshot.docs.length = ${snapshot.docs.length}');
      
      return snapshot.docs.map((doc) {
        // Safe casting to Map<String, dynamic>
        final data = doc.data() as Map<String, dynamic>?;
        print('DEBUG: Processing doc \${doc.id} | data is null? \${data == null}');
        
        final shipment = ShipmentModel.fromMap(data, doc.id);
        return shipment;
      }).toList();
    }).handleError((error) {
      print('ERROR: Firestore stream error: $error');
      // If the stream fails entirely, we can't emit a clean list from here easily, but we log it.
      // Returning empty list on stream error so the UI handles it as empty? Or let the stream error propagate to StreamBuilder.
      throw error; 
    });
  }
}
