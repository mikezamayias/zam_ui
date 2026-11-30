# Platform rules

This file is the spec for the platform-adaptive release, zam_ui 0.5.0.
It states what stays the same on every platform, what adapts, the values each platform uses and where each value comes from.

## Identity and platform

zam_ui keeps its own look on iOS and on Android.
Its palette, surfaces, radii character, shadows, icon set, button variants and font never change with the platform.
Platform adaptation never swaps in Apple or Google colors or fonts.

zam_ui adapts the spacing, sizes, element structure and behavior of each component to the platform.
iOS follows Apple's Human Interface Guidelines (HIG).
Android follows Material Design 3 (M3).

## Platform resolution

`ZamPlatform` has two values, `ios` and `android`.
iOS and macOS follow the iOS rules, and every other platform follows the Android rules.

`ZamThemeData.platform` is the one source every widget reads, through `context.zam.platform`.
It is the `platform` passed to `ZamThemeData`, or `ZamPlatform.current` without one.
`ZamPlatform.current` maps `defaultTargetPlatform`, so `debugDefaultTargetPlatformOverride` and `TargetPlatformVariant` still drive it in tests.
Tests and goldens pin a platform with `ZamThemeData(platform: ZamPlatform.ios)` or `theme.copyWith(platform: ...)`.

These widgets already follow `ZamThemeData.platform`:

- `ZamPageRoute` with `ZamPageTransition.platform` runs the iOS slide and back swipe or the Android fade.
- `ZamScaffold` handles the status bar tap under the iOS rules only.
- `ZamScrollBehavior` scrolls with iOS or Android physics when the theme pins a platform, and follows the target platform otherwise.
- `ZamTextField` and `ZamSelectionArea` draw iOS or Android selection handles, edit menu gaps and magnifier lens.
- `ZamPressable` renders iOS or Android press feedback.

Two branches stay on `defaultTargetPlatform`, because they separate touch from desktop input rather than iOS from Android rules.
`ZamReorderableList` starts a drag at once on desktop and after a long press on touch platforms.
The text magnifier shows only on iOS and Android devices.
`ZamTextSelectionControls()` built by an app follows `ZamPlatform.current`, because it has no context.

## Foundation API

```dart
enum ZamPlatform {
  ios,
  android;

  static ZamPlatform fromTargetPlatform(TargetPlatform platform);
  static ZamPlatform get current;
}

enum ZamPlatformMetrics {
  ios,
  android;

  static ZamPlatformMetrics of(ZamPlatform platform);
  // Fields: see the metrics table.
}

class ZamThemeData {
  ZamThemeData({
    required ZamColorTokens colors,
    required ZamIconSet icons,
    ZamTypographyTokens typography = const ZamTypographyTokens(),
    ZamPlatform? platform,
    // Other parameters unchanged.
  });

  final ZamPlatform? platformOverride;
  ZamPlatform get platform;
  ZamPlatformMetrics get metrics;
  ZamTypographyTokens get typography; // Bound to [platform].
  ZamThemeData copyWith({ZamPlatform? platform /* , ... */});
}

class ZamTypographyTokens {
  const ZamTypographyTokens({
    String fontFamily = openRunde,
    List<String> fontFamilyFallback = const <String>[],
  });

  static const String openRunde = 'packages/zam_ui/Open Runde';
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight semibold = FontWeight.w600;

  ZamTypographyTokens forPlatform(ZamPlatform platform);

  TextStyle largeTitle(BuildContext context, {Color? color});
  TextStyle title(BuildContext context, {Color? color});
  TextStyle headline(BuildContext context, {Color? color});
  TextStyle body(BuildContext context, {Color? color});
  TextStyle subhead(BuildContext context, {Color? color});
  TextStyle footnote(BuildContext context, {Color? color});
  TextStyle caption(BuildContext context, {Color? color});
  TextStyle label(BuildContext context, {Color? color});
}
```

A component reads `context.zam.metrics` for sizes and `context.zam.platform` for structure.
It reads `context.zam.typography` for text, which is already sized for the platform.
It renders press feedback only through `ZamPressable`.
It never imports Material or Cupertino.

## Metrics

All sources are files in the Flutter 3.50 SDK under `packages/flutter/lib/src`.
`cupertino/` holds the iOS values and `material/` holds the generated M3 defaults.
The same citations sit next to each value in `lib/src/tokens/zam_platform_metrics.dart`.

| Field | iOS | iOS source | Android | Android source |
| --- | --- | --- | --- | --- |
| `minTapTarget` | 44 | `cupertino/constants.dart` `kMinInteractiveDimensionCupertino` | 48 | `material/constants.dart` `kMinInteractiveDimension` |
| `listRowHeight` | 44 | `cupertino/list_tile.dart` `_kMinHeight` (28 + 2 x 8) | 56 | `material/list_tile.dart` one-line tile height |
| `listRowWithSubtitleHeight` | 48 | `cupertino/list_tile.dart` `_kMinHeightWithSubtitle` (28 + 2 x 10) | 72 | `material/list_tile.dart` two-line tile height |
| `topBarHeight` | 44 | `cupertino/nav_bar.dart` `_kNavBarPersistentHeight` | 64 | `material/app_bar.dart` `_AppBarDefaultsM3` `toolbarHeight` |
| `largeTitleTopBarHeight` | 96 | `cupertino/nav_bar.dart` 44 + `_kNavBarLargeTitleHeightExtension` 52 | 152 | `material/app_bar.dart` `_LargeScrollUnderFlexibleConfig.expandedHeight` |
| `topBarIconSize` | 32 | `cupertino/nav_bar.dart` `IconThemeData(size: 32.0)` on leading and trailing | 24 | `material/app_bar.dart` `_AppBarDefaultsM3` icon size |
| `navigationBarHeight` | 50 | `cupertino/bottom_tab_bar.dart` `_kTabBarHeight` | 80 | `material/navigation_bar.dart` `_NavigationBarDefaultsM3` `height` |
| `navigationBarIconSize` | 30 | `cupertino/bottom_tab_bar.dart` `iconSize` default | 24 | `material/navigation_bar.dart` `_NavigationBarDefaultsM3` icon size |
| `buttonHeight` | 44 | `cupertino/constants.dart` `kCupertinoButtonMinSize` large | 40 | `material/filled_button.dart` `minimumSize` `Size(64, 40)` |
| `compactButtonHeight` | 28 | `cupertino/constants.dart` `kCupertinoButtonMinSize` small | 32 | `material/chip.dart` `_kChipHeight` |
| `fieldHeight` | 44 | No Cupertino constant, the iOS minimum tap target | 56 | M3 text field container height, no single Flutter constant |
| `searchFieldHeight` | 36 | `cupertino/nav_bar.dart` `_kSearchFieldHeight` | 56 | `material/search_anchor.dart` `SearchBar` minimum height |
| `dialogMinWidth` | 270 | `cupertino/dialog.dart` `_kCupertinoDialogWidth` (fixed width) | 280 | `material/dialog.dart` `BoxConstraints(minWidth: 280.0)` |
| `dialogMaxWidth` | 270 | `cupertino/dialog.dart` `_kCupertinoDialogWidth` | 560 | `material/dialog.dart` documentation, the M3 maximum |
| `dialogRadius` | 14 | `cupertino/dialog.dart` `_kCornerRadius` | 28 | `material/dialog.dart` `_DialogDefaultsM3` shape |
| `dialogPadding` | 20 | `cupertino/dialog.dart` `_kDialogEdgePadding` | 24 | `material/dialog.dart` `titlePadding` and `_DialogDefaultsM3.actionsPadding` |
| `dialogActionHeight` | 45 | `cupertino/dialog.dart` `_kDialogMinButtonHeight` | 40 | `material/filled_button.dart` `minimumSize` height |
| `sheetTopRadius` | 12 | `cupertino/sheet.dart` `BorderRadius.vertical(top: Radius.circular(12))` | 28 | `material/bottom_sheet.dart` `_BottomSheetDefaultsM3` shape |
| `sheetHandleSize` | 36 x 5 | `cupertino/sheet.dart` `dragHandleWidth`, `dragHandleHeight` | 32 x 4 | `material/bottom_sheet.dart` `dragHandleSize` |
| `sheetMaxWidth` | unbounded | No Cupertino limit | 640 | `material/bottom_sheet.dart` `BoxConstraints(maxWidth: 640)` |
| `toastAlignment` | top center | No Cupertino toast, iOS banners enter from the top | bottom center | `material/snack_bar.dart`, a snack bar sits at the bottom |
| `pageTransitionDuration` | 500 ms | `cupertino/route.dart` `kTransitionDuration` | 450 ms | `material/page_transitions_theme.dart` `kTransitionMilliseconds` |
| `pressedContentOpacity` | 0.4 | `cupertino/button.dart` `pressedOpacity` default | 1 (none) | M3 does not dim content |
| `pressedLayerOpacity` | 0 (none) | iOS draws no state layer | 0.10 | `material/filled_button.dart` pressed overlay |
| `pressDuration` | 120 ms | `cupertino/button.dart` `kFadeOutDuration` | 200 ms | `material/ink_highlight.dart` `_kDefaultHighlightFadeDuration` |
| `releaseDuration` | 180 ms | `cupertino/button.dart` `kFadeInDuration` | 200 ms | `material/ink_highlight.dart` `_kDefaultHighlightFadeDuration` |

### Where the SDK disagrees with the brief

- `material/snack_bar.dart` defaults the M3 snack bar to `SnackBarBehavior.fixed`, not floating.
  zam_ui toasts float, which is zam_ui's look, so only the bottom placement is taken from M3.
  The 4 second display time (`_snackBarDisplayDuration`) matches.
- `material/constants.dart` `kToolbarHeight` is 56, the Material 2 height.
  The M3 top app bar is 64, from `_AppBarDefaultsM3`, and that is the value used.

## Type scale

Every role uses Open Runde.
iOS sizes are Apple's HIG text styles at the default Large size.
Android sizes are Flutter's M3 2021 type scale in `material/typography.dart` (`_M3Typography`).
Sizes and line heights are in logical pixels, written size/line.

| Role | Use | iOS (HIG style) | Android (M3 style) | Weight |
| --- | --- | --- | --- | --- |
| `largeTitle` | Screen title above the content | 34/41 Large Title | 28/36 headlineMedium | 600 |
| `title` | Empty state title, prominent heading | 22/28 Title 2 | 24/32 headlineSmall | 600 |
| `headline` | Section, card, dialog and toast title | 17/22 Headline | 16/24 titleMedium | 600 |
| `body` | Body text and list row titles | 17/22 Body | 16/24 bodyLarge | 400 |
| `subhead` | Secondary text and list row subtitles, muted | 15/20 Subhead | 14/20 bodyMedium | 400 |
| `footnote` | Helper, error and footer text, muted | 13/18 Footnote | 12/16 bodySmall | 400 |
| `caption` | Small labels such as tab labels, muted | 12/16 Caption 1 | 12/16 labelMedium | 400 |
| `label` | Button, pill and field labels | 15/20 Subhead | 14/20 labelLarge | 600 |

HIG Title 1, Title 3, Callout and Caption 2 have no role, because no zam_ui widget needs them.
M3 display styles and titleSmall and labelSmall have no role for the same reason.
M3 sets titleMedium and the label styles in weight 500, and zam_ui sets them in 600 under the two-weight rule.
HIG sets Large Title and Title 2 in Regular, and zam_ui sets its two title roles in SemiBold so that titles read as titles in its own look.
The HIG sizes were checked against `https://developer.apple.com/tutorials/data/design/human-interface-guidelines/typography.json` on 2026-11-30.

The roles replace the 0.4 roles as follows.
`display` and `screenTitle` became `largeTitle`.
`emptyTitle` became `title`.
The 0.4 `title` became `headline`.
`bodySmall` became `subhead`, and `bodyLarge` became `body`.
`monoCaption` and `monoCaps` were removed with `monoFontFamily`, and `ZamStatTile` labels use `caption`.
The size, line height and weight parameters were removed, because the platform sets the scale.

`ZamTypographyTokens.toShadTextTheme()` and `toShadStyle()` carry the same scale into shad, so shad's own text, such as button labels and field text, uses it too.

## Two weights

zam_ui uses two font weights: Regular 400 (`ZamTypographyTokens.regular`) and SemiBold 600 (`ZamTypographyTokens.semibold`).
No other weight appears in any zam_ui widget.
`test/src/tokens/zam_typography_tokens_test.dart` enforces this three ways.
It checks every role and every style handed to shad on both platforms.
It scans `lib/` for any other `FontWeight` constant.
It renders the kit's text-bearing widgets on both platforms and checks the weight of every text span.

## Font

zam_ui owns the font, Open Runde, a rounded derivative of Inter with full Greek.
It ships in `assets/fonts/open_runde/` as `OpenRunde-Regular.otf` (400) and `OpenRunde-Semibold.otf` (600).
`pubspec.yaml` declares both faces under `flutter: fonts:` as the family `Open Runde`.
An app that depends on zam_ui gets it as `packages/zam_ui/Open Runde` without declaring it, which is `ZamTypographyTokens.openRunde`.
Open Runde is licensed under the SIL Open Font License, Version 1.1 (OFL), whose text is in `assets/fonts/open_runde/OFL.txt`.
The OFL allows bundling the font with software, and requires the license to travel with the font files.
`fontFamilyFallback` stays as the one hook for scripts Open Runde lacks.

## Press feedback

`ZamPressable` is the one place that renders press feedback.
Under the iOS rules the content dims to opacity 0.4 while pressed.
Under the Android rules a state layer in the palette's foreground color at opacity 0.10 covers the content, clipped to the pressable's radius.
Both fade in over `pressDuration` and out over `releaseDuration`, and switch at once when the platform asks to reduce motion.
A hover draws a lighter layer on both, and keyboard focus draws a ring on both.
Components that need press feedback wrap their content in `ZamPressable` and draw none of their own.

## Components for the next phase

Each line says what differs per platform.
Everything not listed stays zam_ui's own on both.

- Top bar: iOS is 44 tall with a centered title and a 96-tall large-title variant, with 32 icons.
  Android is 64 tall with a leading title and a 152-tall large variant, with 24 icons.
- Navigation bar: iOS is a floating capsule with a faint highlight behind the active tab, 50 tall, 30 icons and `caption` labels.
  Android is an 80-tall bar with the M3 pill indicator (64 x 32 stadium, `material/navigation_bar.dart` `_kIndicatorWidth`, `_kIndicatorHeight`) behind the active icon, 24 icons and `caption` labels.
  Both use zam_ui colors.
- List row and list group: iOS rows are 44, or 48 with a subtitle, in an inset group with separators inset to the text (`cupertino/list_section.dart` 14 and 42).
  Android rows are 56, or 72 with a subtitle, with full-width or no dividers.
  The group radius stays zam_ui's.
- Button: iOS standard height 44 and compact 28.
  Android standard height 40 and compact 32.
  Variants and colors stay zam_ui's.
- Icon button: the hit area is `minTapTarget`, 44 on iOS and 48 on Android, around a zam_ui icon.
- Switch: iOS track is 51 x 31 (`cupertino/switch.dart`), Android track is 52 x 32 (`material/switch.dart`), both in zam_ui colors.
  The hit area is `minTapTarget`.
- Checkbox: the hit area is `minTapTarget`.
  The box shape stays zam_ui's.
- Text field: iOS height 44, Android height 56, with the label above the field on both.
- Search field: iOS height 36 inside the top bar area.
  Android height 56 as a full-width bar.
- Select: the trigger uses `fieldHeight`.
  iOS opens the options in a sheet or menu anchored per HIG, and Android opens a menu below the field.
- Dialog: iOS is 270 wide with radius 14, padding 20, centered text and 45-tall actions stacked or side by side.
  Android is 280 to 560 wide with radius 28, padding 24, leading-aligned text and right-aligned 40-tall actions.
- Sheet: iOS top radius 12 with a 36 x 5 handle and no width cap.
  Android top radius 28 with a 32 x 4 handle and a 640 maximum width.
- Toast: iOS enters at the top, Android at the bottom (`toastAlignment`).
- Empty state: text sizes follow the type scale, and the action button follows the button heights.
- Filter pill: height `compactButtonHeight` (28 on iOS, 32 on Android) inside a `minTapTarget` hit area.
- Section header: iOS uses `footnote` in the muted color above an inset group.
  Android uses `label` at the list's leading inset.
- Screen header: iOS uses `largeTitle` that collapses into the 44 top bar.
  Android uses `largeTitle` in the 152 large top bar that collapses to 64.

`ZamSizeTokens.minTapTarget` (44) and `androidMinTapTarget` (48) predate the metrics.
Components move to `context.zam.metrics.minTapTarget` as the next phase adapts them.
