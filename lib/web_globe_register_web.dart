import 'dart:html' as html;
// ignore: undefined_prefixed_name
import 'dart:ui_web' as ui_web;

/// Registers the 'globe-view' platform view factory for web.
/// This creates an iframe pointing to globe/globe.html.
void registerGlobeView() {
  ui_web.platformViewRegistry.registerViewFactory(
    'globe-view',
    (int viewId) {
      final iframe = html.IFrameElement()
        ..src = 'globe/globe.html'
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..setAttribute('allow', 'autoplay; fullscreen; webgl');
      return iframe;
    },
  );
}
