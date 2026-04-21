// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

void registerGlobeViewFactory() {
  ui_web.platformViewRegistry.registerViewFactory(
    'globe-view',
    (int viewId) {
      final html.DivElement element = html.DivElement()
        ..id = 'globe-container-$viewId'
        ..style.width = '100%'
        ..style.height = '100%'
        // CRITICAL: disable pointer events on this element AND propagate up.
        ..style.pointerEvents = 'none';

      // After insertion, walk up the DOM and disable pointer events on all
      // wrapper divs that Flutter's platform view engine creates.
      Future.delayed(const Duration(milliseconds: 100), () {
        html.HtmlElement? parent = element.parent as html.HtmlElement?;
        while (parent != null) {
          final tag = parent.tagName.toLowerCase();
          // Stop at the flutter view / glass pane boundary.
          if (tag == 'body' ||
              tag == 'flutter-view' ||
              tag == 'flt-glass-pane') {
            break;
          }
          parent.style.pointerEvents = 'none';
          parent = parent.parent as html.HtmlElement?;
        }
      });

      return element;
    },
  );
}
