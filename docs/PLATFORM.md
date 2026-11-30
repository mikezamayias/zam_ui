# Platform rules

This file describes the platform-adaptive release, zam_ui 0.5.4, as built.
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

These widgets follow `ZamThemeData.platform`:

- Shell: `ZamScaffold`, `ZamPageRoute` with `ZamPageTransition.platform`, `ZamScrollBehavior` when the theme pins a platform.
- Navigation: `ZamNavigationBar`, `ZamScreenHeader`, `ZamSectionHeader`.
- Lists: `ZamListTile`, `ZamListGroup`, `ZamDivider`.
- Buttons and controls: `ZamButton`, `ZamAsyncButton`, `ZamIconButton`, `ZamFilterPill`, `ZamCheckbox`, `ZamSwitch`, `ZamTapTarget`, `ZamPressable`.
- Fields: `ZamTextField`, `ZamSearchField`, `ZamSelect`, `ZamSelectionArea`.
- Overlays: `ZamDialog`, `ZamDialogAction`, `ZamDialogSurface`, `showZamSheet`, `ZamToast`.
- Text: every type role of `ZamTypographyTokens`, through `ZamThemeData.typography`.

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
It renders press feedback only through `ZamPressable`, with one exception, `ZamSwitch` (see [Press feedback](#press-feedback)).
It never imports Material or Cupertino.

## Metrics

The metrics hold the values that differ per platform and that more than one component uses or an app plausibly needs.
Geometry that only one component uses stays private in that component's file, next to its source comment.
All sources are files in the Flutter 3.50 SDK under `packages/flutter/lib/src`.
`cupertino/` holds the iOS values and `material/` holds the generated M3 defaults.
The same citations sit next to each value in `lib/src/tokens/zam_platform_metrics.dart`.

| Field | iOS | iOS source | Android | Android source |
| --- | --- | --- | --- | --- |
| `minTapTarget` | 44 | `cupertino/constants.dart` `kMinInteractiveDimensionCupertino` | 48 | `material/constants.dart` `kMinInteractiveDimension` |
| `listRowHeight` | 44 | `cupertino/list_tile.dart` `_kMinHeight` (28 + 2 x 8) | 56 | `material/list_tile.dart` one-line tile height |
| `listRowWithSubtitleHeight` | 48 | `cupertino/list_tile.dart` `_kMinHeightWithSubtitle` (28 + 2 x 10) | 72 | `material/list_tile.dart` two-line tile height |
| `listRowPadding` | start 14, end 14 | `cupertino/list_tile.dart` `_kNotchedPadding` | start 16, end 24 | `material/list_tile.dart` `_LisTileDefaultsM3` `contentPadding` |
| `topBarHeight` | 44 | `cupertino/nav_bar.dart` `_kNavBarPersistentHeight` | 64 | `material/app_bar.dart` `_AppBarDefaultsM3` `toolbarHeight` |
| `largeTitleTopBarHeight` | 96 | `cupertino/nav_bar.dart` 44 + `_kNavBarLargeTitleHeightExtension` 52 | 152 | `material/app_bar.dart` `_LargeScrollUnderFlexibleConfig.expandedHeight`, for an app's own large bar, unused by `ZamScreenHeader` |
| `topBarIconSize` | 32 | `cupertino/nav_bar.dart` `IconThemeData(size: 32.0)` on leading and trailing | 24 | `material/app_bar.dart` `_AppBarDefaultsM3` icon size |
| `navigationBarHeight` | 50 | `cupertino/bottom_tab_bar.dart` `_kTabBarHeight` | 80 | `material/navigation_bar.dart` `_NavigationBarDefaultsM3` `height` |
| `navigationBarIconSize` | 30 | `cupertino/bottom_tab_bar.dart` `iconSize` default | 24 | `material/navigation_bar.dart` `_NavigationBarDefaultsM3` icon size |
| `buttonHeight` | 44 | `cupertino/constants.dart` `kCupertinoButtonMinSize` large | 40 | `material/filled_button.dart` `minimumSize` `Size(64, 40)` |
| `compactButtonHeight` | 28 | `cupertino/constants.dart` `kCupertinoButtonMinSize` small | 32 | `material/chip.dart` `_kChipHeight` |
| `compactButtonPadding` | 12 | `cupertino/constants.dart` `kCupertinoButtonPadding` small | 16 | `material/filter_chip.dart` padding 8 plus `labelPadding` 8 |
| `fieldHeight` | 44 | No Cupertino constant, the iOS minimum tap target | 56 | M3 text field container height, no single Flutter constant |
| `fieldPadding` | 12 sides, 8 above and below | No Cupertino constant, the side padding of the kit's search field | 16 all round | M3 text field content padding, so one 24 line fills the 56 box |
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
| `stateLayerSize` | 0 (none) | iOS draws no state layer | 40 | `material/constants.dart` `kRadialReactionRadius` 20 |
| `pressDuration` | 120 ms | `cupertino/button.dart` `kFadeOutDuration` | 200 ms | `material/ink_highlight.dart` `_kDefaultHighlightFadeDuration` |
| `releaseDuration` | 180 ms | `cupertino/button.dart` `kFadeInDuration` | 200 ms | `material/ink_highlight.dart` `_kDefaultHighlightFadeDuration` |
| `modalBarrierColor(brightness)` | black at 0.2 (`0x33000000`) in light, 0.48 (`0x7A000000`) in dark | `cupertino/route.dart` `kCupertinoModalBarrierColor`, a `CupertinoDynamicColor.withBrightness` (`cupertino/colors.dart`) | black at 0.32 (`0x52000000`) in both | `material/color_scheme.dart` `scrim` (black), at Compose Material 3 `ScrimTokens.ContainerOpacity` 0.32 |

### Where the SDK disagrees with the brief

- `material/snack_bar.dart` defaults the M3 snack bar to `SnackBarBehavior.fixed`, not floating.
  zam_ui toasts float, which is zam_ui's look, so only the bottom placement is taken from M3.
  The 4 second display time (`_snackBarDisplayDuration`) matches.
- `material/constants.dart` `kToolbarHeight` is 56, the Material 2 height.
  The M3 top app bar is 64, from `_AppBarDefaultsM3`, and that is the value used.
- `material/dialog.dart` and `material/bottom_sheet.dart` default the barrier to `Colors.black54`, the Material 2 scrim.
  The M3 scrim is the `scrim` role, black, at 0.32, which Flutter does not encode as a constant, so the value comes from Compose Material 3 `ScrimTokens.ContainerOpacity`.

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
`pubspec.yaml` lists `OFL.txt` under `flutter: licenses:`, so the build adds it to every app's NOTICES, which the app's license page reads as the entry "Open Runde".
The first line of `OFL.txt` is that entry name, and the copyright lines carry the font files' own notice (name ID 0, "Copyright 2023 Laurids Kern") and Inter's.
`test/src/tokens/zam_font_license_test.dart` reads both from the test bundle's NOTICES and the font files.
`fontFamilyFallback` stays as the one hook for scripts Open Runde lacks.

## Press feedback

`ZamPressable` is the one place that renders press feedback.
Under the iOS rules the content dims to opacity 0.4 while pressed.
Under the Android rules a state layer in the palette's foreground color at opacity 0.10 covers the content, clipped to the pressable's radius.
Both fade in over `pressDuration` and out over `releaseDuration`, and switch at once when the platform asks to reduce motion.
A hover draws a lighter layer on both, and keyboard focus draws a ring on both.
Components that need press feedback wrap their content in `ZamPressable` and draw none of their own.

`ZamSwitch` is the one exception, which the owner accepted.
Its press feedback is part of the thumb: the iOS thumb stretches toward the middle while pressed, and the Android thumb grows inside a `stateLayerSize` state layer.
A `ZamPressable` around the switch could only dim or cover the whole track, so the switch draws its pressed thumb and state layer in its own painter.
It still takes `pressedLayerOpacity` for the state layer and the palette's `foreground` for its color.

## Accessibility

The kit's text roles reach 4.5:1 on the surfaces they are drawn on, and the boundary a control needs to be identified reaches 3:1 (WCAG 1.4.11), in light, dark and OLED.
Tap targets come from `context.zam.metrics.minTapTarget`, and every widget lays out without clipping at 1.3x text.

`palette.primaryText`, the accent as text and icons, reaches 4.5:1 on the background and the card by default.
When `ZamSurfaceColors.primaryText` is null, zam_ui moves the primary color's OKLCH lightness just far enough to reach 4.5:1 on both, keeping its hue, with `ZamOklchColor.withContrast`.
A primary that already reaches 4.5:1 is used as it is, and an explicit `primaryText` is never changed.
The active iOS navigation label and icon sit on the translucent capsule taken over the page background, and on the highlight while it is behind them, so `ZamNavigationBar` moves `primaryText` the same way to reach 4.5:1 on both.
It takes each blend as the 8-bit color the screen holds, so the ratio holds on the drawn pixels.
The capsule's shadow is drawn only outside the capsule, as iOS draws its tab bar's, so it never shows through the translucent fill.
In 0.5.1 it did, and Healpen measured its pastel teal label at 4.41:1 on the device's pixels.
`test/src/components/zam_navigation_bar_pixels_test.dart` reads the rendered highlight with Open Runde loaded and checks 4.5:1 in light, dark and OLED.

Framed text fields, select triggers, search fields and filter pills edge in `palette.mutedControl`, the role the checkbox and the switch already use.
It defaults to `mutedForeground`, which reaches 4.8:1 on the light background and card, 4.4:1 on light `muted`, 6.9:1 or more on the dark and OLED background and card, and 5.8:1 on dark `muted`.
The edge stays a hairline, so the look stays calm, and no new role was added.
`palette.border` and `palette.input` measure 1.0:1 to 1.4:1 on the surfaces, so they stay for decorative edges only, such as card, dialog and sheet borders and dividers.

A selected `ZamFilterPill` fills with `palette.primaryControl`, moved with `ZamOklchColor.withContrast` to reach 3:1 on the background and the card.
An idle pill is transparent, so the selected fill differs from an idle pill and from the page by 3:1, and its label is the black or white that reads on it at 4.5:1 or more.
The 0.5.0 fill, `secondary`, measured 1.0:1 to 2.1:1 on the page for the tested seeds.

The iOS `ZamSwitch` keeps the white thumb, a platform trait, and moves its on-track instead.
The on-track takes `palette.primaryControl` to 3:1 on the background and `muted`, the off-track fill, then darkens it, where needed, until the white thumb reaches 3:1 on it.
A pastel accent in a dark theme took the white thumb to 1.4:1 to 2.5:1 in 0.5.0, and now measures 3.0:1, with the track at 6.5:1 or more on the page and 4.9:1 on `muted`.
A hairline thumb edge was not used, because the same pastels as an unchanged `primaryControl` in light mode left the track itself at 1.4:1 to 2.5:1 on the page, which only a derived track fixes, and the thumb keeps its platform look.

Kit text keeps its words whole at large text sizes.
`ZamDialog` titles, messages and `ZamDialogAction` labels, toast titles and `Text` descriptions, `ZamListTile` titles and subtitles, and `ZamSectionHeader` and `ZamScreenHeader` titles and subtitles follow the system text size only as far as their widest word fits their width.
Each lowers the scale for that text alone, one hundredth at a time, and never below the default size, where a word that still does not fit wraps.
The widest word is the widest run the text engine cannot break, so the fit holds in every script.
`ZamNavigationBar` labels count as one word, so a label shrinks to fit its slot, down to the default size, before it ends in an ellipsis, and the long-press tooltip shows it at the full text size.

The `ZamSearchField` text field's semantics node covers the whole field, at least `minTapTarget` tall, as the framed `ZamTextField`'s node covers its box.

`test/src/tokens/zam_contrast_test.dart` checks both across several seeds and all three modes.

## Components

Each line says what differs per platform.
Everything not listed stays zam_ui's own on both.

- `ZamScaffold`: on Android the bottom bar takes its own room below the body, and the body's bottom padding is removed.
  On iOS the bottom bar floats over the body, which fills the screen so content scrolls under it.
  The body's `MediaQuery` bottom padding is then the bar's height, so a `ListView` or a scrolling `ZamScreen` ends clear of the bar.
  Only iOS scrolls to the top on a status bar tap.
- `ZamNavigationBar` with `ZamNavigationDestination`s: on iOS a translucent, blurred capsule floats 16 from the screen edges, 50 tall, with 30 icons and a faint highlight that slides behind the active tab.
  Its shadow falls only outside the capsule.
  On Android a full-width 80-tall bar on the card color has the M3 pill indicator (64 x 32, `material/navigation_bar.dart` `_kIndicatorWidth`, `_kIndicatorHeight`) in a soft accent tint behind the active icon, with 24 icons.
  On both the active destination shows in the accent and SemiBold, at 4.5:1 on what it sits on, labels use `caption` up to 1.3x text and shrink to fit their slot, and a long press shows the full label.
- `ZamScreenHeader`: on iOS a 44 top bar with a back chevron and label, then the title as a leading large title in the room up to 96, with 32 icons.
  On Android a 64 M3 top app bar with a back arrow and the title leading in the `title` role, with 24 icons.
  zam_ui does not draw the M3 152 large top bar, because its Android header keeps the title in the bar.
  An optional `subtitle` in the muted `subhead` role sits 2 under the title text at the title's start inset, under the large title on iOS and in the bar on Android, which grows to hold both.
  The Android bar centers the title and subtitle while they fit its 64, and once they are taller it keeps 18 above the title and below the subtitle.
  The 18 is the room `material/app_bar.dart` `_AppBarDefaultsM3` leaves around its title, a `titleLarge` line 28 tall (`material/typography.dart`, 22 x 1.27) centered in the 64 `toolbarHeight`.
- `ZamSectionHeader`: a small muted header above a grouped list, in `footnote` on iOS and `label` on Android, with 16 above and 6 or 8 below.
  It is not a card, dialog or sheet title, which use the `headline` or `title` role.
- `ZamListTile`: on iOS rows are 44, or 48 with a subtitle, with `listRowPadding`, a 30 leading slot and a chevron on a tappable row without a trailing widget.
  On Android rows are 56, or 72 with a subtitle, with `listRowPadding`, a 24 leading slot and no chevron.
- `ZamListGroup`: the rows on one rounded zam_ui surface, clipped to its corners.
  On iOS each separator starts at the text of the row above it (`cupertino/list_section.dart` 14 and 42).
  On Android the separators run the full width.
- `ZamDivider`: one physical pixel (1 / devicePixelRatio) thick on iOS, and 1 dp on Android (`material/divider.dart` `_DividerDefaultsM3` thickness 1).
  The list separators and the iOS alert separators use it.
- `ZamButton` and `ZamAsyncButton`: on iOS small is a 28 capsule, medium 44 and large 50, both on the theme's large radius.
  On Android small is 32, medium 40 and large 56, all stadium shaped.
  Small uses `compactButtonPadding` on both, and a button shorter than `minTapTarget` keeps a hit area that size.
- `ZamIconButton`: on iOS a 44 square on the large radius, and on Android a 40 circle in a 48 hit area.
- `ZamFilterPill`: a `compactButtonHeight` capsule (28 on iOS, 32 on Android) with `compactButtonPadding` inside a `minTapTarget` hit area.
  A selected pill fills with the accent control color on both.
- `ZamCheckbox`: on iOS a 22 box whose content dims while pressed, and on Android an 18 box in a `stateLayerSize` state layer.
  The box keeps zam_ui's rounded square.
- `ZamSwitch`: on iOS a 51 x 31 track (`cupertino/switch.dart`) whose thumb stretches while pressed, and on Android a 52 x 32 track (`material/switch.dart`) whose thumb grows in a state layer.
  Both use zam_ui colors for the track and sit in a `minTapTarget` hit area.
  The iOS thumb is always white with the soft shadow of `cupertino/thumb_painter.dart` (`ZamShadowTokens.switchThumb`), a platform trait, on an on-track that reaches 3:1 with it, and the Android thumb is the black or white that reads on the track.
- `ZamTapTarget`: gives a child a hit area of at least `minTapTarget` without changing its drawn size.
- `ZamTextField` with `framed`, and `ZamFormField`: the box is `fieldHeight` tall, 44 on iOS and 56 on Android, with `fieldPadding`, and the label sits above the field on both.
- `ZamSearchField`: on iOS 36 tall on a 10 radius with an 18 icon, and on Android 56 tall as a stadium with a 24 icon.
  On both its semantics node fills a `minTapTarget` tall hit area.
- `ZamSelect`: the trigger matches a framed text field, and the options open in a list below it, or above it without room, on both.
- `ZamDialog` with `ZamDialogAction`s, on `ZamDialogSurface`: on iOS a 270-wide alert with radius 14, padding 20, centered text and 45-tall actions, side by side split by a hairline or stacked.
  On Android a 280 to 560 wide dialog with radius 28, padding 24, leading text and 40-tall text actions at the trailing edge in a 48 hit area.
  With an icon, Android centers the icon and the title and keeps the message at the leading edge, as M3 does, and iOS centers all three.
  On iOS the actions stack when a label at the system text size does not fit half the row, and then each label keeps its words whole in the full width.
- `showZamSheet`: on iOS top radius 12 with a 36 x 5 grabber 5 below the edge in a 15 band, and no width cap.
  On Android top radius 28 with a 32 x 4 handle in a 48 row and a 640 maximum width.
- `showZamDialog` and `showZamSheet` dim the screen with `modalBarrierColor` for the active brightness unless the app passes `barrierColor`.
- `ZamToast`: on iOS a compact capsule enters below the status bar, with radius 24.
  On Android a snack bar on the inverse surface enters at the bottom across the width, one line 48 tall.
  Its action draws in the inverse roles, as M3 inversePrimary does, so a ghost, outline or link button reaches 4.5:1 on that surface.
  It keeps zam_ui's toast radius 12 instead of the M3 snack bar's 4, as part of zam_ui's look.
  A bottom toast sits 16 above the highest of the safe area, the highest `ZamScaffold` bottom bar on screen and the keyboard.
  A bar under a route that another opaque route covers does not count.
  A top toast sits 16 below the status bar.
  An app's `offset` in `ZamToast.showCustom` adds to that placement, so an app needs no avoidance of its own for the bar or the keyboard.
  The toast is placed when it shows, and a keyboard that opens or closes while it shows does not move it.
- `ZamPageRoute`: on iOS the page slides in from the trailing edge, and the page below shifts by a third and dims under black at 0.1, close to `cupertino/route.dart` `_kCupertinoPageTransitionBarrierColor` (`0x18000000`, 0.094).
  The dim fades in with the page and runs during the back swipe, and it is gone once the page has settled, so a page that paints no background of its own is never darkened at rest.
  On Android the page fades in while it slides a short distance, with no dim.
- Pages, dialogs, sheets and toasts appear at once when the platform asks to reduce motion, and a released iOS back swipe settles at once.
  The swipe itself still follows the finger.
- `ZamApp` sets the system bar style for the active brightness: a transparent status bar, an Android navigation bar in the opaque page background, and dark icons on a light theme and light icons on a dark one.
  Below Android 15 Flutter draws behind the navigation bar only when the app opts into `SystemUiMode.edgeToEdge`, so a transparent bar would show the window background from the app's `styles.xml`, which follows the phone's light or dark mode and can hide the bar's icons.
  Flutter sets the navigation bar color on Android 8 to 14 (API 26 to 34) and its divider color on Android 9 to 14 (API 28 to 34), and Android 15 and later draw the app behind the bar and ignore both.
  A screen overrides it with its own `AnnotatedRegion<SystemUiOverlayStyle>`.
- `ZamEmptyState`: text sizes follow the type scale, and the action button follows the button heights.

`ZamSizeTokens.minTapTarget` (44) and `androidMinTapTarget` (48) predate the metrics, and no zam_ui widget reads them any more.
