part of '../tokens.dart';

// Sources, all in the Flutter 3.50 SDK at packages/flutter/lib/src:
// * iOS: cupertino/, which encodes Apple's Human Interface Guidelines (HIG).
// * Android: the generated Material Design 3 (M3) defaults in material/.
// docs/PLATFORM.md lists every value with its file.

/// The sizes, spacing and behavior values that differ between iOS and
/// Android.
///
/// It holds only what the platforms disagree on. Everything else, and the
/// whole look, comes from the other tokens. Read the active set through
/// `context.zam.metrics`.
enum ZamPlatformMetrics {
  /// The iOS values.
  ios(
    platform: ZamPlatform.ios,
    // cupertino/constants.dart kMinInteractiveDimensionCupertino.
    minTapTarget: 44,
    // cupertino/list_tile.dart _kMinHeight (28 leading + 2 * 8).
    listRowHeight: 44,
    // cupertino/list_tile.dart _kMinHeightWithSubtitle (28 + 2 * 10).
    listRowWithSubtitleHeight: 48,
    // cupertino/list_tile.dart _kNotchedPadding, the inset grouped row.
    listRowPadding: EdgeInsetsDirectional.only(start: 14, end: 14),
    // cupertino/nav_bar.dart _kNavBarPersistentHeight.
    topBarHeight: 44,
    // cupertino/nav_bar.dart 44 persistent + 52
    // _kNavBarLargeTitleHeightExtension.
    largeTitleTopBarHeight: 96,
    // cupertino/nav_bar.dart IconThemeData(size: 32) on leading and trailing.
    topBarIconSize: 32,
    // cupertino/bottom_tab_bar.dart _kTabBarHeight.
    navigationBarHeight: 50,
    // cupertino/bottom_tab_bar.dart iconSize default.
    navigationBarIconSize: 30,
    // cupertino/constants.dart kCupertinoButtonMinSize large.
    buttonHeight: 44,
    // cupertino/constants.dart kCupertinoButtonMinSize small.
    compactButtonHeight: 28,
    // cupertino/constants.dart kCupertinoButtonPadding small.
    compactButtonPadding: 12,
    // No Cupertino constant: the minimum tap target.
    fieldHeight: 44,
    // No Cupertino constant: the 12 side padding of the kit's search field,
    // and 8 above and below the text, which the 44 box centres.
    fieldPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    // cupertino/nav_bar.dart _kSearchFieldHeight.
    searchFieldHeight: 36,
    // cupertino/dialog.dart _kCupertinoDialogWidth, a fixed width.
    dialogMinWidth: 270,
    dialogMaxWidth: 270,
    // cupertino/dialog.dart _kCornerRadius.
    dialogRadius: 14,
    // cupertino/dialog.dart _kDialogEdgePadding.
    dialogPadding: 20,
    // cupertino/dialog.dart _kDialogMinButtonHeight.
    dialogActionHeight: 45,
    // cupertino/sheet.dart BorderRadius.vertical(top: Radius.circular(12)).
    sheetTopRadius: 12,
    // cupertino/sheet.dart dragHandleWidth 36, dragHandleHeight 5.
    sheetHandleSize: Size(36, 5),
    sheetMaxWidth: double.infinity,
    // No Cupertino toast. iOS banners enter from the top.
    toastAlignment: Alignment.topCenter,
    // cupertino/route.dart CupertinoPageRoute.kTransitionDuration.
    pageTransitionDuration: Duration(milliseconds: 500),
    // cupertino/button.dart pressedOpacity default.
    pressedContentOpacity: 0.4,
    pressedLayerOpacity: 0,
    // iOS draws no state layer.
    stateLayerSize: 0,
    // cupertino/button.dart kFadeOutDuration and kFadeInDuration.
    pressDuration: Duration(milliseconds: 120),
    releaseDuration: Duration(milliseconds: 180),
  ),

  /// The Android values.
  android(
    platform: ZamPlatform.android,
    // material/constants.dart kMinInteractiveDimension.
    minTapTarget: 48,
    // material/list_tile.dart one-line tile height.
    listRowHeight: 56,
    // material/list_tile.dart two-line tile height.
    listRowWithSubtitleHeight: 72,
    // material/list_tile.dart _LisTileDefaultsM3 contentPadding.
    listRowPadding: EdgeInsetsDirectional.only(start: 16, end: 24),
    // material/app_bar.dart _AppBarDefaultsM3 toolbarHeight.
    topBarHeight: 64,
    // material/app_bar.dart _LargeScrollUnderFlexibleConfig expandedHeight.
    largeTitleTopBarHeight: 152,
    // material/app_bar.dart _AppBarDefaultsM3 iconTheme size.
    topBarIconSize: 24,
    // material/navigation_bar.dart _NavigationBarDefaultsM3 height.
    navigationBarHeight: 80,
    // material/navigation_bar.dart _NavigationBarDefaultsM3 iconTheme size.
    navigationBarIconSize: 24,
    // material/filled_button.dart minimumSize Size(64, 40).
    buttonHeight: 40,
    // material/chip.dart _kChipHeight.
    compactButtonHeight: 32,
    // material/filter_chip.dart padding 8 plus labelPadding 8.
    compactButtonPadding: 16,
    // M3 text field container height. No single Flutter constant.
    fieldHeight: 56,
    // The M3 text field content padding, so one 24 line fills the 56 box.
    fieldPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    // material/search_anchor.dart SearchBar minHeight.
    searchFieldHeight: 56,
    // material/dialog.dart BoxConstraints(minWidth: 280) and the 560 maximum
    // its documentation gives.
    dialogMinWidth: 280,
    dialogMaxWidth: 560,
    // material/dialog.dart _DialogDefaultsM3 shape.
    dialogRadius: 28,
    // material/dialog.dart titlePadding and actionsPadding.
    dialogPadding: 24,
    // material/filled_button.dart minimumSize height, shared by text buttons.
    dialogActionHeight: 40,
    // material/bottom_sheet.dart _BottomSheetDefaultsM3 shape.
    sheetTopRadius: 28,
    // material/bottom_sheet.dart dragHandleSize.
    sheetHandleSize: Size(32, 4),
    // material/bottom_sheet.dart constraints.
    sheetMaxWidth: 640,
    // material/snack_bar.dart: a snack bar sits at the bottom.
    toastAlignment: Alignment.bottomCenter,
    // material/page_transitions_theme.dart FadeForwardsPageTransitionsBuilder
    // kTransitionMilliseconds.
    pageTransitionDuration: Duration(milliseconds: 450),
    pressedContentOpacity: 1,
    // material/filled_button.dart pressed overlay opacity.
    pressedLayerOpacity: 0.1,
    // material/constants.dart kRadialReactionRadius 20.
    stateLayerSize: 40,
    // material/ink_highlight.dart _kDefaultHighlightFadeDuration.
    pressDuration: Duration(milliseconds: 200),
    releaseDuration: Duration(milliseconds: 200),
  );

  const ZamPlatformMetrics({
    required this.platform,
    required this.minTapTarget,
    required this.listRowHeight,
    required this.listRowWithSubtitleHeight,
    required this.listRowPadding,
    required this.topBarHeight,
    required this.largeTitleTopBarHeight,
    required this.topBarIconSize,
    required this.navigationBarHeight,
    required this.navigationBarIconSize,
    required this.buttonHeight,
    required this.compactButtonHeight,
    required this.compactButtonPadding,
    required this.fieldHeight,
    required this.fieldPadding,
    required this.searchFieldHeight,
    required this.dialogMinWidth,
    required this.dialogMaxWidth,
    required this.dialogRadius,
    required this.dialogPadding,
    required this.dialogActionHeight,
    required this.sheetTopRadius,
    required this.sheetHandleSize,
    required this.sheetMaxWidth,
    required this.toastAlignment,
    required this.pageTransitionDuration,
    required this.pressedContentOpacity,
    required this.pressedLayerOpacity,
    required this.stateLayerSize,
    required this.pressDuration,
    required this.releaseDuration,
  });

  /// The values for [platform].
  static ZamPlatformMetrics of(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => ios,
    ZamPlatform.android => android,
  };

  /// The platform these values are for.
  final ZamPlatform platform;

  /// The scrim that dims the screen behind a dialog or a sheet in
  /// [brightness].
  ///
  /// * iOS: cupertino/route.dart kCupertinoModalBarrierColor, a
  ///   CupertinoDynamicColor.withBrightness (cupertino/colors.dart) of black
  ///   at 0x33 (0.2) in light and 0x7A (0.48) in dark.
  /// * Android: the M3 scrim, the color scheme's scrim role, black
  ///   (material/color_scheme.dart), at 0.32 (0x52), Compose Material 3
  ///   ScrimTokens.ContainerOpacity. Flutter's own dialog and sheet keep the
  ///   Material 2 Colors.black54.
  Color modalBarrierColor(Brightness brightness) => switch (this) {
    ios =>
      brightness == Brightness.dark
          ? const Color(0x7A000000)
          : const Color(0x33000000),
    android => const Color(0x52000000),
  };

  /// Minimum size of a touch target in both directions.
  final double minTapTarget;

  /// Minimum height of a one-line list row.
  final double listRowHeight;

  /// Minimum height of a list row with a subtitle.
  final double listRowWithSubtitleHeight;

  /// Space between a list row's edges and its content, at the start and the
  /// end. A section header or a custom row lines up with the rows by it.
  final EdgeInsetsDirectional listRowPadding;

  /// Height of the top bar without a large title.
  final double topBarHeight;

  /// Height of the top bar with its large title expanded.
  final double largeTitleTopBarHeight;

  /// Size of the icons in the top bar.
  final double topBarIconSize;

  /// Height of the bottom navigation bar, without the safe area.
  final double navigationBarHeight;

  /// Size of the icons in the bottom navigation bar.
  final double navigationBarIconSize;

  /// Height of a standard button.
  final double buttonHeight;

  /// Height of a compact button or pill. A shorter control keeps a
  /// [minTapTarget] hit area.
  final double compactButtonHeight;

  /// Space on each side of a compact button's or pill's label.
  final double compactButtonPadding;

  /// Height of a single-line text field.
  final double fieldHeight;

  /// Space between a field's edge and its text, shared by the select
  /// trigger.
  final EdgeInsets fieldPadding;

  /// Height of a search field.
  final double searchFieldHeight;

  /// Minimum width of a dialog.
  final double dialogMinWidth;

  /// Maximum width of a dialog.
  final double dialogMaxWidth;

  /// Corner radius of a dialog.
  final double dialogRadius;

  /// Padding between a dialog's edge and its content.
  final double dialogPadding;

  /// Minimum height of a dialog action.
  final double dialogActionHeight;

  /// Radius of a bottom sheet's top corners.
  final double sheetTopRadius;

  /// Size of a bottom sheet's drag handle.
  final Size sheetHandleSize;

  /// Maximum width of a bottom sheet.
  final double sheetMaxWidth;

  /// Where a toast appears.
  final Alignment toastAlignment;

  /// Duration of the platform page transition.
  final Duration pageTransitionDuration;

  /// Opacity of pressable content while pressed. 1 leaves it unchanged.
  final double pressedContentOpacity;

  /// Opacity of the foreground state layer drawn over pressed content.
  /// 0 draws none.
  final double pressedLayerOpacity;

  /// Size of the round state layer behind a small control such as a
  /// checkbox or a switch thumb. 0 draws none.
  final double stateLayerSize;

  /// How long press feedback takes to appear.
  final Duration pressDuration;

  /// How long press feedback takes to clear after release.
  final Duration releaseDuration;
}
