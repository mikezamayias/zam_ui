part of '../tokens.dart';

// One row of the type scale: font size and line height in logical pixels.
typedef _ZamTypeSize = ({double size, double line});

// The type roles. iOS sizes are Apple's HIG text styles at the default Large
// size. Android sizes are Flutter's M3 2021 type scale in
// material/typography.dart (`_M3Typography`).
enum _ZamTypeRole {
  // HIG Large Title. M3 headlineMedium, the large top app bar title.
  largeTitle(
    ios: (size: 34, line: 41),
    android: (size: 28, line: 36),
    weight: ZamTypographyTokens.semibold,
  ),
  // HIG Title 2. M3 headlineSmall, the dialog headline.
  title(
    ios: (size: 22, line: 28),
    android: (size: 24, line: 32),
    weight: ZamTypographyTokens.semibold,
  ),
  // HIG Headline. M3 titleMedium.
  headline(
    ios: (size: 17, line: 22),
    android: (size: 16, line: 24),
    weight: ZamTypographyTokens.semibold,
  ),
  // HIG Body. M3 bodyLarge.
  body(ios: (size: 17, line: 22), android: (size: 16, line: 24)),
  // HIG Subhead. M3 bodyMedium.
  subhead(ios: (size: 15, line: 20), android: (size: 14, line: 20)),
  // HIG Footnote. M3 bodySmall.
  footnote(ios: (size: 13, line: 18), android: (size: 12, line: 16)),
  // HIG Caption 1. M3 labelMedium, the navigation bar label.
  caption(ios: (size: 12, line: 16), android: (size: 12, line: 16)),
  // HIG Subhead, emphasized. M3 labelLarge, the button and chip label.
  label(
    ios: (size: 15, line: 20),
    android: (size: 14, line: 20),
    weight: ZamTypographyTokens.semibold,
  );

  const _ZamTypeRole({
    required this.ios,
    required this.android,
    this.weight = ZamTypographyTokens.regular,
  });

  final _ZamTypeSize ios;
  final _ZamTypeSize android;
  final FontWeight weight;

  _ZamTypeSize sizeFor(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => ios,
    ZamPlatform.android => android,
  };
}

/// The type scale: a small set of roles, sized for the platform, in the
/// font `zam_ui` ships.
///
/// Every role uses [fontFamily], which defaults to Open Runde from this
/// package's assets, so apps need no font setup. Every role uses one of two
/// weights, [regular] or [semibold].
///
/// Sizes follow the platform the tokens are bound to. `ZamThemeData.typography`
/// returns tokens bound to the theme's platform. Unbound tokens follow
/// [ZamPlatform.current].
class ZamTypographyTokens {
  /// Creates typography tokens in [fontFamily].
  const ZamTypographyTokens({
    this.fontFamily = openRunde,
    this.fontFamilyFallback = const <String>[],
  }) : _platform = null;

  const ZamTypographyTokens._bound(
    this.fontFamily,
    this.fontFamilyFallback,
    this._platform,
  );

  /// Open Runde, the font `zam_ui` declares in its `pubspec.yaml`, qualified
  /// with the package name so that apps load it without declaring it.
  static const String openRunde = 'packages/zam_ui/Open Runde';

  /// The regular weight (400).
  static const FontWeight regular = FontWeight.w400;

  /// The SemiBold weight (600), the only other weight `zam_ui` uses.
  static const FontWeight semibold = FontWeight.w600;

  /// The font family of every role. Defaults to [openRunde].
  final String fontFamily;

  /// Families tried, in order, for characters [fontFamily] has no glyph for.
  ///
  /// The consuming app loads these fonts. Empty leaves the fallback to the
  /// platform.
  final List<String> fontFamilyFallback;

  final ZamPlatform? _platform;

  /// A copy whose sizes follow [platform].
  ///
  /// `ZamThemeData.typography` already returns bound tokens, so widgets
  /// rarely call this.
  ZamTypographyTokens forPlatform(ZamPlatform platform) =>
      ZamTypographyTokens._bound(fontFamily, fontFamilyFallback, platform);

  /// The screen title above the content: HIG Large Title (34/41) on iOS,
  /// M3 headlineMedium (28/36) on Android. SemiBold.
  TextStyle largeTitle(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.largeTitle, color ?? _foreground(context));

  /// A prominent title, such as an empty state title: HIG
  /// Title 2 (22/28) on iOS, M3 headlineSmall (24/32) on Android. SemiBold.
  TextStyle title(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.title, color ?? _foreground(context));

  /// A section, card or alert title: HIG Headline (17/22) on iOS, M3
  /// titleMedium (16/24) on Android. SemiBold.
  TextStyle headline(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.headline, color ?? _foreground(context));

  /// Body text and list row titles: HIG Body (17/22) on iOS, M3 bodyLarge
  /// (16/24) on Android.
  TextStyle body(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.body, color ?? _foreground(context));

  /// Secondary text such as list row subtitles, in the muted color: HIG
  /// Subhead (15/20) on iOS, M3 bodyMedium (14/20) on Android.
  TextStyle subhead(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.subhead, color ?? _muted(context));

  /// Helper, error and footer text, in the muted color: HIG Footnote (13/18)
  /// on iOS, M3 bodySmall (12/16) on Android.
  TextStyle footnote(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.footnote, color ?? _muted(context));

  /// Small labels such as navigation bar labels, in the muted color: HIG
  /// Caption 1 (12/16) on iOS, M3 labelMedium (12/16) on Android.
  TextStyle caption(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.caption, color ?? _muted(context));

  /// Control labels such as buttons, pills and field labels: HIG Subhead
  /// (15/20) on iOS, M3 labelLarge (14/20) on Android. SemiBold.
  TextStyle label(BuildContext context, {Color? color}) =>
      _style(_ZamTypeRole.label, color ?? _foreground(context));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZamTypographyTokens &&
          other.runtimeType == runtimeType &&
          other.fontFamily == fontFamily &&
          other._platform == _platform &&
          listEquals(other.fontFamilyFallback, fontFamilyFallback);

  @override
  int get hashCode =>
      Object.hash(fontFamily, _platform, Object.hashAll(fontFamilyFallback));

  /// Converts the tokens into a [ShadTextTheme] whose styles follow the type
  /// scale, in [fontFamily] with [fontFamilyFallback].
  ShadTextTheme toShadTextTheme() {
    final largeTitle = _style(_ZamTypeRole.largeTitle, null);
    final title = _style(_ZamTypeRole.title, null);
    final headline = _style(_ZamTypeRole.headline, null);
    final body = _style(_ZamTypeRole.body, null);
    final subhead = _style(_ZamTypeRole.subhead, null);
    return ShadTextTheme(
      h1Large: largeTitle,
      h1: largeTitle,
      h2: title,
      h3: title,
      h4: headline,
      p: body,
      blockquote: body,
      table: subhead,
      list: body,
      lead: body,
      large: headline,
      small: _style(_ZamTypeRole.label, null),
      muted: subhead,
      family: fontFamily,
    );
  }

  /// shad's default style with its text roles, which shad components read,
  /// set to the type scale's sizes and weights.
  ShadStyleTokens toShadStyle() => ShadStyleTokens.nova.copyWith(
    title: _role(_ZamTypeRole.headline),
    label: _role(_ZamTypeRole.label),
    body: _role(_ZamTypeRole.subhead),
    caption: _role(_ZamTypeRole.caption, weight: semibold),
    overline: _role(_ZamTypeRole.caption, weight: semibold),
    field: _role(_ZamTypeRole.body),
  );

  ShadTextRole _role(_ZamTypeRole role, {FontWeight? weight}) {
    final size = role.sizeFor(_platform ?? ZamPlatform.current);
    return ShadTextRole(
      fontSize: size.size,
      fontWeight: weight ?? role.weight,
      letterSpacing: 0,
      height: size.line / size.size,
    );
  }

  TextStyle _style(_ZamTypeRole role, Color? color) {
    final size = role.sizeFor(_platform ?? ZamPlatform.current);
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback.isEmpty
          ? null
          : fontFamilyFallback,
      fontSize: size.size,
      height: size.line / size.size,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: role.weight,
      letterSpacing: 0,
      color: color,
    );
  }

  static Color _foreground(BuildContext context) =>
      ShadTheme.of(context).colorScheme.foreground;

  static Color _muted(BuildContext context) =>
      ShadTheme.of(context).colorScheme.mutedForeground;
}
