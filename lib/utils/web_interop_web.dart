@JS()
library interop;

import 'package:js/js.dart';

@JS('highlightFlaggedShipments')
external void _highlightFlaggedShipments(List<dynamic> ids);

class WebInterop {
  static void highlightFlaggedShipments(List<String> ids) {
    // Convert to a JS Array essentially, or directly pass List<dynamic>
    _highlightFlaggedShipments(ids);
  }
}
