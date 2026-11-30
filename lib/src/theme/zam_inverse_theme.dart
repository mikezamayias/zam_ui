part of '../theme.dart';

/// Scopes [child] to the inverse of the active theme, for content drawn on
/// an inverse surface such as the Android toast.
///
/// The inverse surface is the palette's foreground, with the background as
/// its text, as the Material 3 inverse surface roles are. The other roles
/// come from the opposite brightness. Text roles, including the accent as
/// text (Material 3 inversePrimary), move just far enough to reach 4.5:1 on
/// the inverse surface, and the control and focus roles to reach 3:1.
///
/// This is internal to zam_ui and not exported.
class ZamInverseTheme extends StatelessWidget {
  /// Creates a [ZamInverseTheme] around [child].
  const ZamInverseTheme({required this.child, super.key});

  /// The content drawn on the inverse surface.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = ShadTheme.of(context).brightness;
    final inverseBrightness = brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
    final inverse = context.zam._inverse(brightness);
    final palette = inverse.palette(inverseBrightness);
    final shadData = inverse
        .toShadThemeData(inverseBrightness)
        .copyWith(
          // shad draws a link in the raw primary, so the inverse link takes
          // the accent text color that reaches 4.5:1.
          linkButtonTheme: ShadButtonTheme(
            foregroundColor: palette.primaryText,
            hoverForegroundColor: palette.primaryText,
          ),
        );
    return ZamTheme(
      data: inverse,
      child: ShadTheme(
        data: shadData,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: palette.foreground),
          child: IconTheme.merge(
            data: IconThemeData(color: palette.foreground),
            child: child,
          ),
        ),
      ),
    );
  }
}

extension on ZamThemeData {
  /// This theme with every brightness resolving to the inverse of the
  /// [brightness] palette.
  ZamThemeData _inverse(Brightness brightness) {
    final active = palette(brightness);
    final surface = active.foreground;
    final onSurface = active.background;
    final base = colors.forBrightness(
      brightness == Brightness.light ? Brightness.dark : Brightness.light,
    );
    Color reach(Color color, double ratio) => ZamOklchColor.withContrast(
      color,
      surfaces: [surface],
      minContrast: ratio,
    );
    final tone = ZamSurfaceColors(
      background: surface,
      foreground: onSurface,
      card: surface,
      cardForeground: onSurface,
      popover: surface,
      popoverForeground: onSurface,
      muted: base.muted,
      mutedForeground: reach(base.mutedForeground, 4.5),
      border: base.border,
      input: base.input,
      destructive: base.destructive,
      destructiveForeground: base.destructiveForeground,
      success: base.success,
      warning: base.warning,
      info: base.info,
      secondary: base.secondary,
      secondaryForeground: base.secondaryForeground,
      accent: base.accent,
      accentForeground: base.accentForeground,
      ring: reach(base.ring ?? colors.primary, 3),
      selection: base.selection,
      primaryText: reach(base.primaryText ?? colors.primary, 4.5),
      primaryControl: base.primaryControl,
      mutedControl: reach(base.mutedControl ?? base.mutedForeground, 3),
      placeholderText: reach(base.placeholderText ?? base.mutedForeground, 4.5),
      destructiveText: reach(base.destructiveText ?? base.destructive, 4.5),
    );
    return copyWith(
      colors: ZamColorTokens(
        primary: colors.primary,
        primaryForeground: colors.primaryForeground,
        light: tone,
        dark: tone,
        oled: tone,
        black: colors.black,
        white: colors.white,
        transparent: colors.transparent,
      ),
    );
  }
}
