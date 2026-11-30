part of '../utils.dart';

/// Helper utilities for color manipulation and contrast calculations.
abstract final class ZamColorUtils {
  /// Pure black color constant (`0xFF000000`).
  static const black = Color(0xFF000000);

  /// Pure white color constant (`0xFFFFFFFF`).
  static const white = Color(0xFFFFFFFF);

  /// Fully transparent color constant (`0x00000000`).
  static const transparent = Color(0x00000000);

  /// A dark backdrop barrier color (`0xCC000000`), the dialog and sheet
  /// default before 0.5.1. They now default to the platform scrim,
  /// `ZamPlatformMetrics.modalBarrierColor`.
  static const barrier = Color(0xCC000000);

  /// Returns black or white, whichever has the higher WCAG 2 contrast
  /// ratio on [color].
  static Color readableOn(Color color) {
    final luminance = color.computeLuminance();
    final onWhite = 1.05 / (luminance + 0.05);
    final onBlack = (luminance + 0.05) / 0.05;
    return onBlack >= onWhite ? black : white;
  }

  /// The WCAG 2 contrast ratio of [a] and [b], from 1 to 21. Alpha is
  /// ignored.
  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance() + 0.05;
    final lb = b.computeLuminance() + 0.05;
    return la > lb ? la / lb : lb / la;
  }

  /// Linearly interpolates between [base] color and [overlay] by [amount].
  static Color mix(Color base, Color overlay, double amount) {
    final t = amount.clamp(0, 1).toDouble();
    return Color.fromARGB(
      _lerp(_channel(base.a), _channel(overlay.a), t),
      _lerp(_channel(base.r), _channel(overlay.r), t),
      _lerp(_channel(base.g), _channel(overlay.g), t),
      _lerp(_channel(base.b), _channel(overlay.b), t),
    );
  }

  static int _channel(double value) {
    return (value * 255).round().clamp(0, 255);
  }

  static int _lerp(int a, int b, double t) => (a + (b - a) * t).round();
}
