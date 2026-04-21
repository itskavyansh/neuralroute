// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:async';
import 'dart:html' as html;

StreamSubscription<html.Event>? listenAutoModeClicked(void Function() callback) {
  return html.window.on['autoModeClicked'].listen((_) => callback());
}

void updateAutoModeButton({required bool isEnabled}) {
  final btn = html.document.getElementById('autoModeBtn');
  if (btn == null) return;
  if (isEnabled) {
    btn.text = '⚙ AUTO MODE ON';
    btn.style.background = '#2E8B57';
    btn.style.boxShadow = '0 4px 20px rgba(46,139,87,0.5)';
  } else {
    btn.text = '⚙ AUTO MODE OFF';
    btn.style.background = '#404050';
    btn.style.boxShadow = '0 4px 12px rgba(0,0,0,0.4)';
  }
}

void hideAutoModeButton() {
  // 1. Hide the HTML button itself.
  final btn = html.document.getElementById('autoModeBtn');
  if (btn != null) {
    btn.style.pointerEvents = 'none';
    btn.style.opacity = '0';
  }

  // 2. Disable pointer events on ALL Flutter platform view overlay containers.
  //    Flutter web engine wraps HtmlElementView in overlay divs that sit above
  //    the canvas and capture pointer events — blocking the bottom sheet.
  _setPlatformViewOverlaysPointerEvents('none');
}

void showAutoModeButton() {
  // 1. Restore the HTML button.
  final btn = html.document.getElementById('autoModeBtn');
  if (btn != null) {
    btn.style.pointerEvents = 'auto';
    btn.style.opacity = '1';
  }

  // 2. Restore platform view overlays.
  _setPlatformViewOverlaysPointerEvents('auto');
}

/// Finds all platform view overlay/container elements that Flutter's web engine
/// creates and sets their pointer-events style. These elements have tag names
/// like `flt-platform-view-slot` or are divs inside the glass pane with
/// platform view styling.
void _setPlatformViewOverlaysPointerEvents(String value) {
  // Target the platform view slot elements.
  final slots = html.document.querySelectorAll('flt-platform-view-slot');
  for (final slot in slots) {
    if (slot is html.HtmlElement) {
      slot.style.pointerEvents = value;
    }
  }

  // Target platform view overlays (divs wrapping the HtmlElementView content).
  final overlays = html.document.querySelectorAll('flt-platform-view');
  for (final overlay in overlays) {
    if (overlay is html.HtmlElement) {
      overlay.style.pointerEvents = value;
    }
  }

  // Also hit any divs with class containing 'platform-view' that Flutter might use.
  final glassPanes = html.document.querySelectorAll('flt-glass-pane');
  for (final gp in glassPanes) {
    if (gp is html.HtmlElement) {
      // Find direct children that are overlay containers.
      for (final child in gp.children) {
        if (child is html.HtmlElement &&
            child.style.position == 'absolute' &&
            child.tagName != 'CANVAS') {
          child.style.pointerEvents = value;
        }
      }
    }
  }

  // Nuclear option: find ALL absolutely-positioned divs above the canvas that
  // aren't the button itself and set pointer-events on them.
  final allOverlays = html.document.querySelectorAll(
    'flt-platform-view, flt-platform-view-slot, '
    '[style*="pointer-events"][style*="position: absolute"]'
  );
  for (final el in allOverlays) {
    if (el is html.HtmlElement && el.id != 'autoModeBtn') {
      el.style.pointerEvents = value;
    }
  }
}

void removeAutoModeButton() {
  html.document.getElementById('autoModeBtn')?.remove();
}
