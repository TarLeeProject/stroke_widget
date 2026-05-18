import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// A utility class providing image processing capabilities, specifically for
/// extracting vector paths from pixel data.
class ImagePathTool {
  /// Extracts all contour outlines from the given [image] and combines them into a single [Path].
  ///
  /// This method reads the raw RGBA bytes of the image, identifies the boundaries of
  /// opaque regions based on the [alphaThreshold], traces those boundaries, and constructs
  /// a continuous vector path.
  ///
  /// To ensure smooth edges, contours with more than two points are drawn using
  /// quadratic Bézier curves connecting the midpoints of adjacent segments.
  ///
  /// To keep the main UI thread responsive, the heavy pixel-tracing computation is
  /// automatically offloaded to a separate background isolate via [Isolate.run]
  /// when running on native platforms (Android/iOS/Desktop). On the web, it falls
  /// back to synchronous execution due to single-threaded runtime constraints.
  ///
  /// * [image]: The [ui.Image] from which contours will be extracted.
  /// * [alphaThreshold]: The minimum alpha channel value (0-255) to consider a pixel as opaque.
  ///   Pixels with an alpha value greater than this threshold are treated as part of the shape.
  ///   Defaults to `20`.
  ///
  /// Returns a [Future] that resolves to a Flutter [Path] object representing all detected contours.
  /// Returns an empty [Path] if the image data cannot be retrieved.
  static Future<Path> getAllContoursPath(
    ui.Image image, {
    int alphaThreshold = 20,
  }) async {
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    if (byteData == null) return Path();

    final int width = image.width;
    final int height = image.height;
    final Uint8List pixels = byteData.buffer.asUint8List();

    final input = ContourInput(
      pixels: pixels,
      width: width,
      height: height,
      alphaThreshold: alphaThreshold,
    );

    final List<List<Offset>> allContoursPoints = kIsWeb
        ? _calculateContoursInIsolate(input)
        : await Isolate.run(() {
            return _calculateContoursInIsolate(input);
          });

    final Path combinedPath = Path();

    for (final points in allContoursPoints) {
      if (points.length > 2) {
        final Offset firstMid = Offset(
          (points[0].dx + points[points.length - 1].dx) / 2,
          (points[0].dy + points[points.length - 1].dy) / 2,
        );
        combinedPath.moveTo(firstMid.dx, firstMid.dy);

        for (int i = 0; i < points.length; i++) {
          final Offset currentPoint = points[i];
          final Offset nextPoint = points[(i + 1) % points.length];
          final double midX = (currentPoint.dx + nextPoint.dx) / 2;
          final double midY = (currentPoint.dy + nextPoint.dy) / 2;
          combinedPath.quadraticBezierTo(
            currentPoint.dx,
            currentPoint.dy,
            midX,
            midY,
          );
        }
        combinedPath.close();
      } else if (points.isNotEmpty) {
        combinedPath.moveTo(points[0].dx, points[0].dy);
        for (int i = 1; i < points.length; i++) {
          combinedPath.lineTo(points[i].dx, points[i].dy);
        }
        combinedPath.close();
      }
    }

    return combinedPath;
  }

  /// Traces the boundaries of opaque pixel clusters using a contour-following algorithm.
  ///
  /// This method implements a variation of Theo Pavlidis' or Moore-Neighbor tracing
  /// algorithm, scanning the image row by row to find opaque starting points, and then
  /// tracing the outer shell of the shape clockwise until it loops back.
  ///
  /// A 2D tracking grid ([visited]) ensures that already discovered contours are not
  /// processed multiple times.
  static List<List<Offset>> _calculateContoursInIsolate(ContourInput input) {
    final int width = input.width;
    final int height = input.height;
    final Uint8List pixels = input.pixels;
    final int alphaThreshold = input.alphaThreshold;

    final visited = List.generate(height, (_) => Uint8List(width));
    final List<List<Offset>> allContours = [];

    bool isOpaque(int x, int y) {
      if (x < 0 || x >= width || y < 0 || y >= height) return false;
      return pixels[(y * width + x) * 4 + 3] > alphaThreshold;
    }

    final List<Offset> directions = [
      const Offset(-1, -1),
      const Offset(0, -1),
      const Offset(1, -1),
      const Offset(1, 0),
      const Offset(1, 1),
      const Offset(0, 1),
      const Offset(-1, 1),
      const Offset(-1, 0),
    ];

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        if (isOpaque(x, y) && visited[y][x] == 0) {
          if (isOpaque(x - 1, y)) continue;

          Offset startPoint = Offset(x.toDouble(), y.toDouble());
          Offset current = startPoint;
          Offset backtrack = Offset(x - 1, y.toDouble());

          final List<Offset> points = [current];
          int iterations = 0;
          int maxIterations = width * height;

          do {
            visited[current.dy.toInt()][current.dx.toInt()] = 1;

            int enterIdx = 0;
            Offset relBacktrack = backtrack - current;
            for (int i = 0; i < 8; i++) {
              if (directions[i] == relBacktrack) {
                enterIdx = i;
                break;
              }
            }

            bool foundNext = false;
            for (int i = 1; i <= 8; i++) {
              int checkIdx = (enterIdx + i) % 8;
              Offset neighbor = current + directions[checkIdx];

              if (isOpaque(neighbor.dx.toInt(), neighbor.dy.toInt())) {
                backtrack = current + directions[(checkIdx + 7) % 8];
                current = neighbor;
                points.add(current);
                foundNext = true;
                break;
              }
            }

            if (!foundNext) break;
            iterations++;
          } while (current != startPoint && iterations < maxIterations);

          if (points.isNotEmpty) {
            allContours.add(points);
          }
        }
      }
    }
    return allContours;
  }
}

/// A data container holding raw image parameters required for contour extraction.
///
/// This structure encapsulates pixel bytes and dimensions so they can be neatly passed
/// into worker isolates or processing functions.
class ContourInput {
  /// The raw RGBA pixel data buffer of the image.
  final Uint8List pixels;

  /// The width of the image in pixels.
  final int width;

  /// The height of the image in pixels.
  final int height;

  /// The threshold value used to differentiate transparent pixels from opaque ones.
  final int alphaThreshold;

  /// Creates a configuration instance for contour calculations.
  ContourInput({
    required this.pixels,
    required this.width,
    required this.height,
    required this.alphaThreshold,
  });
}
