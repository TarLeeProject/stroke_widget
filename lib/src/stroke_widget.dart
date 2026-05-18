import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stroke_widget/src/painter.dart';

import 'capturable/capturable_controller.dart';
import 'capturable/capturable_widget.dart';
import 'image_tools.dart';

/// A wrapper widget that dynamically draws a custom stroke or outline around its [child].
///
/// This widget captures the pixel buffer of the [child], calculates its logical geometric
/// contour lines using an underlying tracking tool, and draws an updated outer stroke
/// under or over it using a [CustomPaint] overlay.
///
/// The contour calculations automatically trigger upon widget modifications, layout adjustments,
/// or structural identity shifts. These heavy pipeline refreshes are bundled with a built-in
/// debounce mechanism to preserve frame rendering efficiency.
class StrokeWrapperWidget extends StatefulWidget {
  /// Creates a [StrokeWrapperWidget] to dynamically outline the given [child].
  ///
  /// * [child]: The target component to trace and outline.
  /// * [color]: The baseline stroke color. Ignored if a custom list of [colors] is specified.
  /// * [thickness]: The total visual thickness of the border stroke.
  /// * [colors]: The gradient colors used to render the outer stroke line.
  StrokeWrapperWidget({
    super.key,
    required this.child,
    Color color = Colors.black,
    this.thickness = 2,
    List<Color>? colors,
  }) : colors = colors ?? [color, color];

  /// The component being observed and wrapped.
  final Widget child;

  /// The list of gradient colors used to dye the drawn stroke path.
  final List<Color> colors;

  /// The visual depth or width of the outline stroke.
  final double thickness;

  @override
  State<StrokeWrapperWidget> createState() => _StrokeWrapperWidgetState();
}

class _StrokeWrapperWidgetState extends State<StrokeWrapperWidget> {
  final _captureController = CapturableController();

  /// Holds the computed source resolution and vector contour path data.
  final _pathNotifier = ValueNotifier<(Size, Path)?>(null);

  Timer? _debounceTimer;

  /// Schedules a contour re-calculation task safely after the active frame layout settles.
  ///
  /// It cancels any existing pending calculations and applies a very short debounce delay
  /// (5 milliseconds) to avoid layout calculation thrashing during rapid consecutive layout triggers.
  void _updatePathAfterUpdating() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _debounceTimer = Timer(const Duration(milliseconds: 5), () {
        _updatePath();
      });
    });
  }

  /// Triggers the background image extraction and contour mapping pipelines.
  ///
  /// This asynchronously captures the underlying raster pixels, maps the coordinates
  /// into a mathematical path vector, and updates [_pathNotifier] to schedule a partial visual repaint.
  Future<void> _updatePath() async {
    final image = await _captureController.captureImage();
    if (image != null) {
      final path = await ImagePathTool.getAllContoursPath(image);
      final size = Size(image.width.toDouble(), image.height.toDouble());
      _pathNotifier.value = (size, path);
    }
  }

  @override
  void initState() {
    _updatePathAfterUpdating();
    super.initState();
  }

  @override
  void didUpdateWidget(StrokeWrapperWidget oldWidget) {
    _updatePathAfterUpdating();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void didChangeDependencies() {
    _updatePathAfterUpdating();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraint) {
        return Stack(
          children: [
            // The background layer responsible for rendering the calculated contour outline.
            Positioned.fill(
              child: ValueListenableBuilder(
                valueListenable: _pathNotifier,
                builder: (context, value, _) {
                  if (value == null) {
                    return SizedBox.shrink();
                  }
                  return CustomPaint(
                    painter: ImagePainter(
                      imageSize: value.$1,
                      path: value.$2,
                      colors: widget.colors,
                      thickness: widget.thickness,
                    ),
                  );
                },
              ),
            ),
            // The foreground interactive layer holding the child and listening to layout shifts.
            NotificationListener<SizeChangedLayoutNotification>(
              onNotification: (notification) {
                _updatePathAfterUpdating();
                return true;
              },
              child: SizeChangedLayoutNotifier(
                child: CapturableWidget(
                  controller: _captureController,
                  child: widget.child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
