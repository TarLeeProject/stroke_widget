# stroke_widget

A Flutter wrapper widget that dynamically draws a custom stroke or outline around its `child`. A `child` can be a simple widget as Container to more complex as Text to multiple widgets in Stack. All widget can be added a stroke with this package.
The stroke can be solid line or gradient.

---

## Preview

|                                                                Preview 1                                                                 | Preview 2 | Preview 3 |
|:----------------------------------------------------------------------------------------------------------------------------------------:|:---------:|:---------:|
| ![P1](https://raw.githubusercontent.com/TarLeeProject/stroke_widget/refs/heads/main/example/Screenshot%202026-05-18%20at%2014.48.00.png) |  ![P2](https://raw.githubusercontent.com/TarLeeProject/stroke_widget/refs/heads/main/example/Screenshot%202026-05-18%20at%2014.48.42.png)  |  ![P3](https://raw.githubusercontent.com/TarLeeProject/stroke_widget/refs/heads/main/example/Screenshot%202026-05-18%20at%2014.55.48.png)  |

---

## Features

*   **Isolate-Powered Tracing**: Offloads heavy pixel-scanning computation to a background worker `Isolate` (on native platforms) to keep the main UI thread at a silky-smooth 60/120 FPS.
*   **Vector Curve Precision**: Smooths out pixelated jagged edges by calculating midpoints and connecting them via quadratic Bézier paths (`quadraticBezierTo`).
*   **Adaptive Scale & Responsiveness**: Listens to widget resize and constraint changes via `SizeChangedLayoutNotifier`, automatically re-tracing and centering the stroke layout.
*   **Shaders & Gradients**: Supports both solid colors and linear vertical gradients applied directly across the stroke's coordinate space.
*   **Memory-Safe Layout**: Includes a built-in 5ms debounce layer to group consecutive lifecycle refreshes and avoid redundant layout thrashing.

---

## Getting started

Add to your `pubspec.yaml`:

```yaml
dependencies:
  stroke_widget: ^1.0.0
```

Then run:

```bash
flutter pub get
```

---

## Usage

### Wrap your widget that you want to add stroke by `StrokeWrapperWidget`

```dart
StrokeWrapperWidget(
  colors: [Colors.blue, Colors.green, Colors.cyan], //Pass this parameter if you want to make stroke gradient,
  //color: Colors.blue, //Pass this color if you want a single color stroke
  thickness: 20,
  child: ...//Widget that you want to add stroke around
)
```