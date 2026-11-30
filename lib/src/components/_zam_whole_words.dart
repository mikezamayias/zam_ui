part of '../components.dart';

/// Shows [child], a [Text], at the system text size only as far as its
/// widest word still fits the width it is given, so a word never breaks
/// inside itself at large text sizes.
///
/// It lowers the text scale for this text alone, one hundredth at a time,
/// and never below the default size, so a word wider than the width even
/// then still wraps. A [Text] with `maxLines: 1` counts as one word, so it
/// shrinks to fit its line before it ends in an ellipsis. [maxTextScale]
/// caps the scale even when the text fits.
///
/// The widest word is the widest run the text engine cannot break, which
/// it measures itself, so the fit holds for every script. A child that is
/// not a plain [Text], such as a [Text.rich], is shown unchanged. It answers
/// intrinsic size queries from the same measurement, so it lays out inside
/// an `IntrinsicHeight` as a plain [Text] does.
class _ZamWholeWords extends StatelessWidget {
  const _ZamWholeWords({required this.child, this.maxTextScale});

  final Widget child;

  final double? maxTextScale;

  @override
  Widget build(BuildContext context) {
    final text = child;
    if (text is! Text || text.data == null) return child;
    final fit = _ZamWordFit.of(context, text, maxTextScale);
    return _ZamWordFitLayout(
      fit: fit,
      builder: (context, constraints) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: fit.scaleFor(constraints.maxWidth),
        child: text,
      ),
    );
  }
}

/// The measurement behind [_ZamWholeWords]: [text] as a [Text] in a given
/// context paints it.
class _ZamWordFit {
  _ZamWordFit.of(BuildContext context, this.text, this.maxTextScale)
    : ambient = MediaQuery.textScalerOf(context),
      textDirection = text.textDirection ?? Directionality.of(context),
      locale = text.locale ?? Localizations.maybeLocaleOf(context),
      textHeightBehavior =
          text.textHeightBehavior ??
          DefaultTextStyle.of(context).textHeightBehavior,
      style = _renderedStyle(context, text);

  final Text text;
  final double? maxTextScale;
  final TextScaler ambient;
  final TextDirection textDirection;
  final Locale? locale;
  final TextHeightBehavior? textHeightBehavior;
  final TextStyle style;

  // How far the scale steps down while it looks for one that fits.
  static const double _step = 0.01;

  static TextStyle _renderedStyle(BuildContext context, Text text) {
    final style = DefaultTextStyle.of(context).style.merge(text.style);
    // ponytail: Text draws bold text one weight up, in the bold weight, and
    // the kit names no weight but its two. Open Runde draws that with its
    // SemiBold face, the heaviest it has, so this measures SemiBold. An app
    // font with a heavier face measures a little narrow under bold text.
    // Measure the bold weight if the kit gains such a font.
    return MediaQuery.boldTextOf(context)
        ? style.merge(const TextStyle(fontWeight: ZamTypographyTokens.semibold))
        : style;
  }

  bool get _oneLine => text.maxLines == 1;

  /// The ambient scale of the text, capped at [maxTextScale].
  double get _cap {
    final fontSize = style.fontSize ?? 14;
    final scale = ambient.scale(fontSize) / fontSize;
    return maxTextScale == null ? scale : math.min(scale, maxTextScale!);
  }

  /// The largest scale, at most [_cap] and at least 1, at which the widest
  /// word fits [maxWidth]. [_cap] when it fits there, when [_cap] is not
  /// above 1, or when the width is unbounded.
  double scaleFor(double maxWidth) {
    final cap = _cap;
    if (!maxWidth.isFinite || cap <= 1) return cap;
    double widthAt(double scale) => _measure(
      scale,
      (painter) =>
          _oneLine ? painter.maxIntrinsicWidth : painter.minIntrinsicWidth,
    );
    final widest = widthAt(cap);
    if (widest <= maxWidth) return cap;
    // Glyph advances grow almost in proportion to the scale, so the
    // estimate lands close, and the steps confirm it on the drawn text.
    var scale = math
        .max(
          1,
          (cap * maxWidth / widest / _step).floorToDouble() * _step,
        )
        .toDouble();
    while (scale > 1 && widthAt(scale) > maxWidth) {
      scale = math.max(1, scale - _step);
    }
    return scale;
  }

  /// The narrowest width the text takes, at its smallest scale.
  double get minIntrinsicWidth =>
      _measure(math.min(1, _cap), (painter) => painter.minIntrinsicWidth);

  /// The width the text takes on one line, at [_cap].
  double get maxIntrinsicWidth =>
      _measure(_cap, (painter) => painter.maxIntrinsicWidth);

  /// The size the text takes in [constraints], at the scale it fits.
  Size sizeIn(BoxConstraints constraints) => constraints.constrain(
    _measure(
      scaleFor(constraints.maxWidth),
      (painter) => painter.size,
      maxWidth: constraints.maxWidth,
    ),
  );

  T _measure<T>(
    double scale,
    T Function(TextPainter painter) read, {
    double maxWidth = double.infinity,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text.data, style: style),
      textAlign: text.textAlign ?? TextAlign.start,
      textDirection: textDirection,
      locale: locale,
      maxLines: text.maxLines,
      ellipsis: text.overflow == TextOverflow.ellipsis ? '…' : null,
      strutStyle: text.strutStyle,
      textHeightBehavior: textHeightBehavior,
      textWidthBasis: text.textWidthBasis ?? TextWidthBasis.parent,
      textScaler: ambient.clamp(maxScaleFactor: scale),
    );
    try {
      painter.layout(maxWidth: maxWidth);
      return read(painter);
    } finally {
      painter.dispose();
    }
  }
}

/// A [LayoutBuilder] for [_ZamWholeWords] that answers intrinsic size and
/// dry layout queries from [fit] instead of refusing them.
class _ZamWordFitLayout extends ConstrainedLayoutBuilder<BoxConstraints> {
  const _ZamWordFitLayout({required this.fit, required super.builder});

  final _ZamWordFit fit;

  @override
  _RenderZamWordFit createRenderObject(BuildContext context) =>
      _RenderZamWordFit(fit);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderZamWordFit renderObject,
  ) => renderObject.fit = fit;
}

class _RenderZamWordFit extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox> {
  _RenderZamWordFit(this._fit);

  _ZamWordFit _fit;

  _ZamWordFit get fit => _fit;

  set fit(_ZamWordFit value) {
    _fit = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _fit.minIntrinsicWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _fit.maxIntrinsicWidth;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _fit.sizeIn(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _fit.sizeIn(constraints);

  @override
  void performLayout() {
    runLayoutCallback();
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      child?.getDistanceToActualBaseline(baseline) ??
      super.computeDistanceToActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child?.hitTest(result, position: position) ?? false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset);
  }
}
