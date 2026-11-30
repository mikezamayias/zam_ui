part of '../tokens.dart';

/// Shadow tokens providing elevation box shadows for cards and navigation bars.
class ZamShadowTokens {
  /// Creates a [ZamShadowTokens] set.
  const ZamShadowTokens();

  /// Returns card elevation shadows tuned for specified [brightness].
  List<BoxShadow> card(Brightness brightness) => brightness == Brightness.dark
      ? const [
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 22,
            spreadRadius: -8,
            color: Color.fromRGBO(0, 0, 0, 0.36),
          ),
        ]
      : const [
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 22,
            spreadRadius: -10,
            color: Color.fromRGBO(30, 26, 20, 0.08),
          ),
        ];

  /// The soft shadow under the white iOS switch thumb, the same in every
  /// brightness.
  ///
  /// From the Flutter 3.50 SDK, packages/flutter/lib/src/cupertino/
  /// thumb_painter.dart: `_kSwitchBoxShadows` and, as a 0.5 spread with no
  /// blur, `_kThumbBorderColor`.
  List<BoxShadow> get switchThumb => const [
    BoxShadow(
      offset: Offset(0, 3),
      blurRadius: 8,
      color: Color.fromRGBO(0, 0, 0, 0.15),
    ),
    BoxShadow(
      offset: Offset(0, 3),
      blurRadius: 1,
      color: Color.fromRGBO(0, 0, 0, 0.06),
    ),
    BoxShadow(spreadRadius: 0.5, color: Color.fromRGBO(0, 0, 0, 0.04)),
  ];

  /// Returns navigation bar shadows tuned for specified [brightness].
  List<BoxShadow> nav(Brightness brightness) => brightness == Brightness.dark
      ? const [
          BoxShadow(
            offset: Offset(0, 10),
            blurRadius: 30,
            spreadRadius: -10,
            color: Color.fromRGBO(0, 0, 0, 0.4),
          ),
        ]
      : const [
          BoxShadow(
            offset: Offset(0, 10),
            blurRadius: 30,
            spreadRadius: -12,
            color: Color.fromRGBO(30, 26, 20, 0.14),
          ),
        ];

  @override
  bool operator ==(Object other) => other is ZamShadowTokens;

  @override
  int get hashCode => (ZamShadowTokens).hashCode;
}
