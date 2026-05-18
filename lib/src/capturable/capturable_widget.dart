import 'package:flutter/material.dart';

import 'capturable_controller.dart';

/// A widget that wraps its child in a [RepaintBoundary] to enable image capture capability.
///
/// This widget acts as the bridge between Flutter's rendering tree and the [CapturableController].
/// Upon instantiation, it attaches a unique [GlobalKey] to the controller, allowing the controller
/// to look up the corresponding [RenderRepaintBoundary] later during the screenshot process.
class CapturableWidget extends StatelessWidget {
  /// The target widget subtree that needs to be captured as an image.
  final Widget child;

  /// The controller instance responsible for triggers and managing the capture operation.
  final CapturableController controller;

  /// Creates a [CapturableWidget] and assigns a new [GlobalKey] to its [controller].
  CapturableWidget({super.key, required this.child, required this.controller}) {
    controller.containerKey = GlobalKey();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(key: controller.containerKey, child: child);
  }
}
