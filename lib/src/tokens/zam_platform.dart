part of '../tokens.dart';

/// The platform whose spacing, sizes, structure and behavior rules `zam_ui`
/// follows.
///
/// The look stays `zam_ui`'s own on both: colors, surfaces, radii character,
/// shadows, icons and the font never change with the platform. Read the
/// active one through `context.zam.platform`, and pin it with
/// `ZamThemeData(platform: ...)`.
enum ZamPlatform {
  /// Apple's Human Interface Guidelines, used on iOS and macOS.
  ios,

  /// Material Design 3, used on Android and every other platform.
  android;

  /// The rules for [platform]: [ios] on iOS and macOS, [android] elsewhere.
  static ZamPlatform fromTargetPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => ZamPlatform.ios,
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.linux ||
        TargetPlatform.windows => ZamPlatform.android,
      };

  /// The rules for [defaultTargetPlatform], read on every call so that
  /// `debugDefaultTargetPlatformOverride` applies.
  static ZamPlatform get current => fromTargetPlatform(defaultTargetPlatform);
}
