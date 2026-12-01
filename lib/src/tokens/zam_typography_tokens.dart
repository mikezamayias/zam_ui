part of '../tokens.dart';

/// Typography tokens: font families, sizes and the two weights.
///
/// [fontFamily] defaults to Open Runde, which `zam_ui` bundles, so apps get it
/// without declaring it. Every style uses only [regular] (400) or [semibold]
/// (600).
class ZamTypographyTokens {
  /// Creates a set of [ZamTypographyTokens].
  const ZamTypographyTokens({
    this.fontFamily = openRunde,
    this.monoFontFamily = 'monospace',
    this.displaySize = 28,
    this.screenTitleSize = 24,
    this.emptyTitleSize = 20,
    this.titleSize = 18,
    this.bodySize = 14,
    this.bodyLargeSize = 16,
    this.bodySmallSize = 13,
    this.labelSize = 12,
    this.captionSize = 11,
    this.monoLabelSize = 10,
    this.bodyLineHeight = 1.5,
    this.inputLineHeight = 1.58,
    this.regular = FontWeight.w400,
    this.semibold = FontWeight.w600,
    this.fontFamilyFallback = const <String>[],
  });

  /// Open Runde, the font `zam_ui` declares in its `pubspec.yaml`, qualified
  /// with the package name so apps can use it without declaring it.
  static const String openRunde = 'packages/zam_ui/Open Runde';

  /// Primary font family name. Defaults to [openRunde].
  final String fontFamily;

  /// Monospace app font family name.
  final String monoFontFamily;

  /// Families tried, in order, for characters the font has no glyph for.
  ///
  /// The consuming app loads these fonts too. Empty leaves the fallback to
  /// the platform.
  final List<String> fontFamilyFallback;

  /// Large display heading font size (28).
  final double displaySize;

  /// Top-level screen title font size (24).
  final double screenTitleSize;

  /// Empty state title font size (20).
  final double emptyTitleSize;

  /// Section heading font size (18).
  final double titleSize;

  /// Regular body text font size (14).
  final double bodySize;

  /// Large body text font size (16).
  final double bodyLargeSize;

  /// Small body text font size (13).
  final double bodySmallSize;

  /// Label font size (12).
  final double labelSize;

  /// Secondary caption font size (11).
  final double captionSize;

  /// Monospace label font size (10).
  final double monoLabelSize;

  /// Standard line height multiplier for body text (1.5).
  final double bodyLineHeight;

  /// Standard line height multiplier for form inputs (1.58).
  final double inputLineHeight;

  /// Regular font weight (w400).
  final FontWeight regular;

  /// Semibold font weight (w600).
  final FontWeight semibold;

  /// Returns [TextStyle] for large display headings.
  TextStyle display(BuildContext context, {Color? color}) =>
      _base(context).h1.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: displaySize,
        fontWeight: semibold,
        letterSpacing: 0,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns [TextStyle] for main screen headers.
  TextStyle screenTitle(BuildContext context, {Color? color}) =>
      _base(context).h2.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: screenTitleSize,
        fontWeight: semibold,
        letterSpacing: 0,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns [TextStyle] for empty state titles.
  TextStyle emptyTitle(BuildContext context, {Color? color}) =>
      _base(context).h3.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: emptyTitleSize,
        fontWeight: semibold,
        letterSpacing: 0,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns [TextStyle] for card and section titles.
  TextStyle title(BuildContext context, {Color? color}) =>
      _base(context).large.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: titleSize,
        fontWeight: semibold,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns standard body [TextStyle].
  TextStyle body(BuildContext context, {Color? color}) =>
      _base(context).p.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: bodySize,
        fontWeight: regular,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns large body [TextStyle].
  TextStyle bodyLarge(BuildContext context, {Color? color}) =>
      _base(context).p.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: bodyLargeSize,
        fontWeight: regular,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns small body [TextStyle].
  TextStyle bodySmall(BuildContext context, {Color? color}) =>
      _base(context).small.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: bodySmallSize,
        fontWeight: regular,
        color: color ?? ShadTheme.of(context).colorScheme.mutedForeground,
      );

  /// Returns label [TextStyle].
  TextStyle label(BuildContext context, {Color? color}) =>
      _base(context).small.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: labelSize,
        fontWeight: semibold,
        color: color ?? ShadTheme.of(context).colorScheme.foreground,
      );

  /// Returns secondary caption [TextStyle].
  TextStyle caption(BuildContext context, {Color? color}) =>
      _base(context).small.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: _fallback,
        fontSize: captionSize,
        fontWeight: regular,
        color: color ?? ShadTheme.of(context).colorScheme.mutedForeground,
      );

  /// Returns monospace caption [TextStyle].
  TextStyle monoCaption(BuildContext context, {Color? color}) => TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: _fallback,
    fontSize: captionSize,
    fontWeight: regular,
    color: color ?? ShadTheme.of(context).colorScheme.mutedForeground,
  );

  /// Returns uppercase monospace label [TextStyle].
  TextStyle monoCaps(BuildContext context, {Color? color}) => TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: _fallback,
    fontSize: monoLabelSize,
    fontWeight: semibold,
    letterSpacing: 0,
    color: color ?? ShadTheme.of(context).colorScheme.mutedForeground,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZamTypographyTokens &&
          other.runtimeType == runtimeType &&
          other.fontFamily == fontFamily &&
          other.monoFontFamily == monoFontFamily &&
          other.displaySize == displaySize &&
          other.screenTitleSize == screenTitleSize &&
          other.emptyTitleSize == emptyTitleSize &&
          other.titleSize == titleSize &&
          other.bodySize == bodySize &&
          other.bodyLargeSize == bodyLargeSize &&
          other.bodySmallSize == bodySmallSize &&
          other.labelSize == labelSize &&
          other.captionSize == captionSize &&
          other.monoLabelSize == monoLabelSize &&
          other.bodyLineHeight == bodyLineHeight &&
          other.inputLineHeight == inputLineHeight &&
          other.regular == regular &&
          other.semibold == semibold &&
          listEquals(other.fontFamilyFallback, fontFamilyFallback);

  @override
  int get hashCode => Object.hashAll([
    fontFamily,
    monoFontFamily,
    displaySize,
    screenTitleSize,
    emptyTitleSize,
    titleSize,
    bodySize,
    bodyLargeSize,
    bodySmallSize,
    labelSize,
    captionSize,
    monoLabelSize,
    bodyLineHeight,
    inputLineHeight,
    regular,
    semibold,
    Object.hashAll(fontFamilyFallback),
  ]);

  /// Converts typography tokens into a [ShadTextTheme] with [fontFamily] and
  /// [fontFamilyFallback] on every style, and every weight moved to [regular]
  /// or [semibold].
  ShadTextTheme toShadTextTheme() {
    final base = ShadTextTheme(family: fontFamily);
    final theme = base.copyWith(
      h1Large: _twoWeights(base.h1Large),
      h1: _twoWeights(base.h1),
      h2: _twoWeights(base.h2),
      h3: _twoWeights(base.h3),
      h4: _twoWeights(base.h4),
      p: _twoWeights(base.p),
      blockquote: _twoWeights(base.blockquote),
      table: _twoWeights(base.table),
      list: _twoWeights(base.list),
      lead: _twoWeights(base.lead),
      large: _twoWeights(base.large),
      small: _twoWeights(base.small),
      muted: _twoWeights(base.muted),
    );
    if (fontFamilyFallback.isEmpty) return theme;
    return theme.apply(fontFamilyFallback: fontFamilyFallback);
  }

  /// shad's style tokens with the text roles shad components read (button
  /// and menu labels, badges, card and dialog titles, tabs) at [semibold]
  /// instead of shad's 500.
  ShadStyleTokens toShadStyle() {
    const nova = ShadStyleTokens.nova;
    return nova.copyWith(
      title: _semiboldRole(nova.title),
      label: _semiboldRole(nova.label),
      caption: _semiboldRole(nova.caption),
      overline: _semiboldRole(nova.overline),
    );
  }

  ShadTextRole _semiboldRole(ShadTextRole role) => ShadTextRole(
    fontSize: role.fontSize,
    fontWeight: semibold,
    letterSpacing: role.letterSpacing,
    height: role.height,
  );

  // Weights of 500 and above become semibold, the rest regular.
  TextStyle _twoWeights(TextStyle style) {
    final weight = style.fontWeight ?? FontWeight.w400;
    return style.copyWith(
      fontWeight: weight.value >= FontWeight.w500.value ? semibold : regular,
    );
  }

  // Null keeps the base style's fallback, so an empty list changes nothing.
  List<String>? get _fallback =>
      fontFamilyFallback.isEmpty ? null : fontFamilyFallback;

  ShadTextTheme _base(BuildContext context) => ShadTheme.of(context).textTheme;
}
