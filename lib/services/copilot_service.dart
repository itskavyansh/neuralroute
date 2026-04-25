import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/copilot_response.dart';

class CopilotService {
  // Backend server URL (Node/Express)
  static const String _backendUrl = 'http://127.0.0.1:3000/chat';

  Future<CopilotResponse> sendMessage(String message) async {
    print("📤 Sending message: $message");

    try {
      final response = await http.post(
        Uri.parse(_backendUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "message": message,
        }),
      );

      print("📡 Status Code: ${response.statusCode}");
      print("📩 Response Body: ${response.body}");

      // SUCCESS
      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;

        // Safety fallback if backend returns unexpected format
        if (!data.containsKey("text")) {
          return CopilotResponse(
            text: "Invalid AI response format",
          );
        }

        return CopilotResponse.fromJson(data);
      }

      // API returned error
      else {
        print("❌ API Error: ${response.statusCode}");
        return CopilotResponse(
          text: "AI server error (${response.statusCode})",
        );
      }
    } catch (e) {
      print("❌ CopilotService Exception: $e");

      return CopilotResponse(
        text: "Unable to connect to AI. Please try again.",
      );
    }
  }
}