import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A controller used to programmatically capture a screenshot of a attached [CapturableWidget].
///
/// It holds the [GlobalKey] assigned by the widget and uses Flutter's rendering pipeline
/// to convert the pixels within the boundary into a [ui.Image].
class CapturableController {
  GlobalKey? _containerKey;

  /// Sets the underlying configuration key.
  ///
  /// This is typically called internally by the constructor of [CapturableWidget].
  set containerKey(GlobalKey key) => _containerKey = key;

  /// Gets the underlying configuration key used to track the render layer.
  GlobalKey? get containerKey => _containerKey;

  /// Captures the attached [CapturableWidget] subtree as a raw [ui.Image].
  ///
  /// The rendering quality is adjusted using the [pixelRatio]. Higher values produce crisper
  /// images but consume more memory and compute time.
  ///
  /// Throws an [Exception] if this controller has not been properly associated with a
  /// [CapturableWidget] prior to invocation.
  ///
  /// Returns a [Future] resolving to the [ui.Image], or `null` if the widget's render object
  /// is not yet laid out, detached, or an exception occurs.
  Future<ui.Image?> captureImage({double pixelRatio = 3.0}) async {
    try {
      if (_containerKey == null) {
        throw Exception(
          "CapturableController has not attached to any CapturableWidget",
        );
      }

      final boundary =
          _containerKey!.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;

      return await boundary.toImage(pixelRatio: pixelRatio);
    } catch (e) {
      debugPrint("Exception: $e");
      return null;
    }
  }
}
