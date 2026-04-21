import 'package:flutter/foundation.dart';

class WebInterop {
  static void highlightFlaggedShipments(List<String> ids) {
    if (kIsWeb) {
      // implementation injected via conditional import or manual js_util.
      // We will define it in the web specific file.
    }
  }
}
