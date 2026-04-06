import '../models/copilot_response.dart';

class CopilotService {
  Future<CopilotResponse> sendMessage(String message) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final lower = message.toLowerCase();

    if (lower.contains("risk")) {
      return CopilotResponse(
        text: "Shipment SHP005 has the highest risk.",
        action: "HIGHLIGHT_SHIPMENT",
        shipmentId: "SHP005",
      );
    }

    if (lower.contains("delay")) {
      return CopilotResponse(
        text: "Delayed shipments: SHP002, SHP005, SHP012",
      );
    }

    return CopilotResponse(
      text: "All shipments look stable currently.",
    );
  }
}