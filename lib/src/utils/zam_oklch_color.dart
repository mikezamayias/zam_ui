part of '../utils.dart';

/// Representation of a color in the OKLCH perceptually uniform color space.
class ZamOklchColor {
  /// Creates a [ZamOklchColor] with specified [lightness], [chroma], and [hue].
  const ZamOklchColor({
    required this.lightness,
    required this.chroma,
    required this.hue,
  });

  // The OKLCH form of an sRGB color, with the matrices of the Oklab
  // reference (Björn Ottosson, 2020) that _oklabToColor inverts.
  factory ZamOklchColor._fromColor(Color color) {
    double linear(double c) => c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    final r = linear(color.r);
    final g = linear(color.g);
    final b = linear(color.b);

    final l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b;
    final m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b;
    final s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b;
    final lc = math.pow(l, 1 / 3).toDouble();
    final mc = math.pow(m, 1 / 3).toDouble();
    final sc = math.pow(s, 1 / 3).toDouble();

    final okL = 0.2104542553 * lc + 0.7936177850 * mc - 0.0040720468 * sc;
    final okA = 1.9779984951 * lc - 2.4285922050 * mc + 0.4505937099 * sc;
    final okB = 0.0259040371 * lc + 0.7827717662 * mc - 0.8086757660 * sc;
    final hue = (math.atan2(okB, okA) * 180 / math.pi + 360) % 360;
    return ZamOklchColor(
      lightness: okL,
      chroma: math.sqrt(okA * okA + okB * okB),
      hue: hue,
    );
  }

  /// Default warm OKLCH color benchmark.
  static const warm = ZamOklchColor(lightness: 0.57, chroma: 0.110, hue: 40);

  /// Default neutral OKLCH color benchmark.
  static const neutral = ZamOklchColor(lightness: 0.47, chroma: 0, hue: 250);

  /// Default cool OKLCH color benchmark.
  static const cool = ZamOklchColor(lightness: 0.57, chroma: 0.080, hue: 160);

  /// Perceptual lightness component (0.0 to 1.0).
  final double lightness;

  /// Perceptual chroma/saturation component.
  final double chroma;

  /// Hue angle in degrees (0 to 360).
  final double hue;

  /// Converts this OKLCH color into a standard sRGB Flutter [Color].
  Color toColor() {
    final hRad = hue * math.pi / 180;
    final a = chroma * math.cos(hRad);
    final b = chroma * math.sin(hRad);
    return _oklabToColor(lightness, a, b);
  }

  /// Returns [color] with its OKLCH lightness moved just far enough to reach
  /// [minContrast] on every color in [surfaces], keeping its hue.
  ///
  /// [color] comes back unchanged when it already reaches [minContrast]. It
  /// lightens on a dark first surface and darkens on a light one. Chroma
  /// drops only where the sRGB gamut has no room for it at the new
  /// lightness, so the hue stays exact.
  static Color withContrast(
    Color color, {
    required List<Color> surfaces,
    required double minContrast,
  }) {
    bool reaches(Color candidate) => surfaces.every(
      (surface) =>
          ZamColorUtils.contrastRatio(candidate, surface) >= minContrast,
    );
    if (surfaces.isEmpty || reaches(color)) return color;

    final base = ZamOklchColor._fromColor(color);
    final lighten = surfaces.first.computeLuminance() < 0.18;
    final target = lighten ? 1.0 : 0.0;
    // Contrast grows as the lightness moves away from the surfaces, so the
    // smallest move that reaches it is found by bisection.
    var near = base.lightness;
    var far = target;
    for (var i = 0; i < 24; i++) {
      final mid = (near + far) / 2;
      if (reaches(_inGamut(mid, base.chroma, base.hue))) {
        far = mid;
      } else {
        near = mid;
      }
    }
    return _inGamut(far, base.chroma, base.hue);
  }

  /// The color at [lightness] and [hue] with the most chroma up to [chroma]
  /// that sRGB can show.
  static Color _inGamut(double lightness, double chroma, double hue) {
    final hRad = hue * math.pi / 180;
    bool fits(double c) {
      final (r, g, b) = _oklabToLinear(
        lightness,
        c * math.cos(hRad),
        c * math.sin(hRad),
      );
      const e = 1e-6;
      return r >= -e &&
          r <= 1 + e &&
          g >= -e &&
          g <= 1 + e &&
          b >= -e &&
          b <= 1 + e;
    }

    var c = chroma;
    if (!fits(c)) {
      var low = 0.0;
      var high = chroma;
      for (var i = 0; i < 16; i++) {
        final mid = (low + high) / 2;
        if (fits(mid)) {
          low = mid;
        } else {
          high = mid;
        }
      }
      c = low;
    }
    return ZamOklchColor(lightness: lightness, chroma: c, hue: hue).toColor();
  }

  /// Interpolates a color along an OKLCH scale based on a normalized [-1, 1] [score].
  static Color scale(
    double score, {
    ZamOklchColor negative = warm,
    ZamOklchColor neutral = neutral,
    ZamOklchColor positive = cool,
  }) {
    final s = score.clamp(-1.0, 1.0);
    final t = (s + 1) / 2;
    if (t < 0.5) {
      return negative._lerpTo(neutral, t * 2).toColor();
    }
    return neutral._lerpTo(positive, (t - 0.5) * 2).toColor();
  }

  /// Returns a 5-step continuous color gradient from negative to positive OKLCH endpoints.
  static List<Color> get gradient => [
    scale(-1),
    scale(-0.5),
    scale(0),
    scale(0.5),
    scale(1),
  ];

  ZamOklchColor _lerpTo(ZamOklchColor b, double t) {
    return ZamOklchColor(
      lightness: _lerpDouble(lightness, b.lightness, t),
      chroma: _lerpDouble(chroma, b.chroma, t),
      hue: _lerpHue(hue, b.hue, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;

  static double _lerpHue(double a, double b, double t) {
    var diff = b - a;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return ((a + diff * t) % 360 + 360) % 360;
  }

  static (double, double, double) _oklabToLinear(double l, double a, double b) {
    final lPrime = l + 0.3963377774 * a + 0.2158037573 * b;
    final mPrime = l - 0.1055613458 * a - 0.0638541728 * b;
    final sPrime = l - 0.0894841775 * a - 1.2914855480 * b;

    final l3 = lPrime * lPrime * lPrime;
    final m3 = mPrime * mPrime * mPrime;
    final s3 = sPrime * sPrime * sPrime;

    return (
      4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
      -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
      -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3,
    );
  }

  static Color _oklabToColor(double l, double a, double b) {
    final (r, g, bl) = _oklabToLinear(l, a, b);

    return Color.fromARGB(
      255,
      _linearToSrgb(r),
      _linearToSrgb(g),
      _linearToSrgb(bl),
    );
  }

  static int _linearToSrgb(double x) {
    final c = x <= 0.0031308
        ? 12.92 * x
        : 1.055 * math.pow(x, 1.0 / 2.4) - 0.055;
    return (c.clamp(0.0, 1.0) * 255).round();
  }
}
