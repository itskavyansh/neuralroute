import 'package:cloud_firestore/cloud_firestore.dart';

class ShipmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Reroutes a shipment by:
  /// 1. Simulating an async backend call (replace with real HTTP call when
  ///    a Cloud Function endpoint is available).
  /// 2. Writing status = "REROUTED" directly to Firestore on success.
  ///
  /// Throws on failure so the caller can show an error SnackBar.
  Future<RerouteResult> rerouteShipment(String shipmentId) async {
    // ── Simulated network delay (replace with real HTTP POST) ─────────────
    // When a Cloud Function endpoint exists, use:
    //
    //   final response = await http.post(
    //     Uri.parse('https://<region>-<project>.cloudfunctions.net/rerouteShipment'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: jsonEncode({'shipmentId': shipmentId}),
    //   );
    //   if (response.statusCode != 200) throw Exception('Server error');
    //   final body = jsonDecode(response.body);
    //
    // For now we simulate a successful response:
    await Future.delayed(const Duration(milliseconds: 1800));

    // ── Write rerouted status to Firestore ────────────────────────────────
    await _db.collection('shipments').doc(shipmentId).update({
      'Status': 'REROUTED',
      'reroutedAt': FieldValue.serverTimestamp(),
    });

    return const RerouteResult(
      success: true,
      newRoute: 'Alternate route via Singapore hub',
      estimatedDelaySaved: 5,
    );
  }
}

class RerouteResult {
  final bool success;
  final String newRoute;
  final int estimatedDelaySaved;

  const RerouteResult({
    required this.success,
    required this.newRoute,
    required this.estimatedDelaySaved,
  });
}
