part of '../components.dart';

/// Tokenized horizontal and vertical divider component.
///
/// Its default thickness follows the platform of the theme
/// ([ZamThemeData.platform]): one physical pixel on iOS, as iOS separators
/// are, and the 1 dp of a Material 3 divider on Android. [ZamListGroup] and
/// [ZamListTile.showDivider] draw their separators with it.
class ZamDivider extends StatelessWidget {
  /// Creates a horizontal [ZamDivider].
  const ZamDivider({
    super.key,
    this.color,
    this.thickness,
    this.indent,
    this.endIndent,
    this.vertical = false,
  });

  /// Creates a vertical [ZamDivider].
  const ZamDivider.vertical({
    super.key,
    this.color,
    this.thickness,
    this.indent,
    this.endIndent,
  }) : vertical = true;

  /// Custom divider color.
  final Color? color;

  /// Custom stroke thickness. Null uses one physical pixel on iOS and
  /// [ZamStrokeTokens.hairline] on Android.
  final double? thickness;

  /// Leading indent padding.
  final double? indent;

  /// Trailing indent padding.
  final double? endIndent;

  /// Whether the divider is orientation vertical.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final scheme = ShadTheme.of(context).colorScheme;
    final effectiveColor = color ?? scheme.border;
    final effectiveThickness =
        thickness ??
        switch (theme.platform) {
          ZamPlatform.ios => 1 / MediaQuery.devicePixelRatioOf(context),
          // material/divider.dart _DividerDefaultsM3 thickness 1.
          ZamPlatform.android => theme.strokes.hairline,
        };

    if (vertical) {
      return Padding(
        padding: EdgeInsets.only(
          top: indent ?? theme.spacing(0),
          bottom: endIndent ?? theme.spacing(0),
        ),
        child: SizedBox(
          width: effectiveThickness,
          child: ColoredBox(color: effectiveColor),
        ),
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: indent ?? theme.spacing(0),
        end: endIndent ?? theme.spacing(0),
      ),
      child: SizedBox(
        height: effectiveThickness,
        width: double.infinity,
        child: ColoredBox(color: effectiveColor),
      ),
    );
  }
}
