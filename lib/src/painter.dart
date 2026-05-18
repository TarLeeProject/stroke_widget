import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A custom painter that scales and draws a vector [path] centered within the available canvas.
///
/// This painter takes an original [imageSize] and fits the [path] into the target canvas
/// using a "box-fit contain" approach, preserving the aspect ratio. It also centers the
/// path horizontally and vertically.
///
/// The stroke of the path is rendered using a linear vertical gradient composed of [colors],
/// and the line thickness is automatically adjusted to maintain a consistent visual weight
/// regardless of the canvas scale factor.
class ImagePainter extends CustomPainter {
  /// The original dimensions of the source image or coordinate space that [path] belongs to.
  final Size imageSize;

  /// The vector path sequence to be rendered on the canvas.
  final Path path;

  /// The list of colors used to create the vertical linear gradient for the path stroke.
  final List<Color> colors;

  /// The desired visual thickness of the path outline, in logical pixels.
  final double thickness;

  /// Creates an [ImagePainter] to render a scaled and centered [path].
  ///
  /// * [imageSize]: The reference boundary size for the coordinates in [path].
  /// * [path]: The vector path data to draw.
  /// * [color]: The fallback solid color if [colors] is not provided. Defaults to [Colors.black].
  /// * [thickness]: The thickness of the stroke. Defaults to `2`.
  /// * [colors]: A list of colors for a vertical gradient shader. If null, a solid gradient
  ///   using the provided [color] will be automatically generated.
  ImagePainter({
    required this.imageSize,
    required this.path,
    Color color = Colors.black,
    this.thickness = 2,
    List<Color>? colors,
  }) : colors = colors ?? [color, color];

  /// Paints the scaled and centered [path] onto the provided [canvas].
  ///
  /// It calculates the scale factor based on a `BoxFit.contain` logic, computes
  /// the required offsets (`dx`, `dy`) to center the drawing area, applies a
  /// coordinate transformation via [canvas.translate] and [canvas.scale], and then
  /// draws the path using a vertical linear gradient shader.
  @override
  void paint(Canvas canvas, Size size) {
    final srcWidth = imageSize.width;
    final srcHeight = imageSize.height;

    // Calculate the 'contain' scale factor based on the aspect ratio constraint.
    final scale = (size.width / srcWidth < size.height / srcHeight)
        ? size.width / srcWidth
        : size.height / srcHeight;

    final dstWidth = srcWidth * scale;
    final dstHeight = srcHeight * scale;

    // Calculate offsets to center the bounding box within the available canvas size.
    final dx = (size.width - dstWidth) / 2;
    final dy = (size.height - dstHeight) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    // Configure the paint with a vertical linear gradient shader from top to bottom.
    final pathPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(0, imageSize.height),
        colors,
        List.generate(colors.length, (index) => index / (colors.length - 1)),
      )
      ..style = PaintingStyle.stroke
      // Divide thickness by scale to ensure the drawn line maintains a uniform width
      // regardless of how much the canvas is scaled up or down.
      ..strokeWidth = thickness / scale
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, pathPaint);
    canvas.restore();
  }

  /// Determines whether the canvas needs to be repainted when a new instance
  /// of [ImagePainter] is provided.
  ///
  /// Returns `true` if either [imageSize] or [path] changes, as these structural
  /// modifications directly alter the final visual output.
  @override
  bool shouldRepaint(covariant ImagePainter oldDelegate) {
    return oldDelegate.imageSize != imageSize || oldDelegate.path != path;
  }
}
