class CopilotResponse {
  final String text;
  final String? action;
  final String? shipmentId;

  CopilotResponse({
    required this.text,
    this.action,
    this.shipmentId,
  });

  factory CopilotResponse.fromJson(Map<String, dynamic> json) {
    return CopilotResponse(
      text: json['text']?.toString() ?? 'No response text provided.',
      action: json['action']?.toString(),
      shipmentId: json['shipmentId']?.toString(),
    );
  }
}
