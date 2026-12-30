import 'package:flutter/widgets.dart';

/// Where the widget holding [key] is on screen, in global logical pixels, or
/// null when it is gone or outside the window.
Rect? visibleRectOf(GlobalKey key) {
  final context = key.currentContext;
  final box = context?.findRenderObject();
  if (context == null || box is! RenderBox || !box.hasSize) return null;
  final view = View.of(context);
  final window = Offset.zero & (view.physicalSize / view.devicePixelRatio);
  final rect = (box.localToGlobal(Offset.zero) & box.size).intersect(window);
  return rect.isEmpty ? null : rect;
}
