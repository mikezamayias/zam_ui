# zam_ui

[![manual CI](https://github.com/mikezamayias/zam_ui/actions/workflows/main.yaml/badge.svg)](https://github.com/mikezamayias/zam_ui/actions/workflows/main.yaml)
[![style: very good analysis](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)
[![License: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](https://opensource.org/licenses/BSD-3-Clause)

A token and theme layer over shad, plus the components Zam apps share.

`zam_ui` provides configurable design tokens, shad theme generation, and
small reusable UI primitives. `zam_ui` ships its font, Open Runde. Apps own their icon package, routing, state
management, and brand presets.

## Platform rules in 0.5.0

`zam_ui` keeps its own look on iOS and Android: palette, surfaces, radii, shadows, icons and the Open Runde font.
Each component takes the platform's spacing, sizes, structure and behavior, Apple's Human Interface Guidelines on iOS and macOS and Material Design 3 everywhere else.
`ZamThemeData.platform` picks the rules, and `ZamThemeData(platform: ZamPlatform.ios)` pins them for tests and goldens.
[docs/PLATFORM.md](docs/PLATFORM.md) lists every value, its source and each component's behavior per platform.

## Direction in 0.4.0

Apps import `package:zam_ui/zam_ui.dart` and no longer import `shad`.
Every widget an app needs from the kit has a `zam_ui` name and a signature that uses only Flutter and `zam_ui` types.
`zam_ui` keeps `shad` as an implementation detail and pins it to one minor range.

`zam_ui` does not set up Material any more.
`package:zam_ui/zam_ui.dart` imports no Material and no Cupertino library, and `ZamApp` no longer inserts a Material theme.
The temporary `ZamMaterial` bridge from `package:zam_ui/material.dart` is removed in 0.5.0.

## Architecture

Dependencies flow one way: utils, then tokens, then theme, then components. Each layer imports only the layers before it.
The shell, text, overlays and controls libraries hold the widgets-layer components, and components build on them.
`ZamApp` in theme uses `ZamPageRoute` and `ZamScrollBehavior` from shell, so those two libraries and theme import each other.

```mermaid
graph TD
    App["Your app"] -->|imports| PublicAPI["package:zam_ui/zam_ui.dart"]
    
    subgraph zam_ui ["zam_ui Package (lib/src/)"]
        PublicAPI --> Components["components/ (UI Primitives & Adapters)"]
        PublicAPI --> Widgets["shell, text, overlays, controls (Widgets-layer Components)"]
        PublicAPI --> Theme["theme/ (Theme Adapters & Context)"]
        PublicAPI --> Tokens["tokens/ (Color, Type, Spacing, Radius)"]
        PublicAPI --> Utils["utils/ (Color & Geometry Calculations)"]
        
        Components --> Theme
        Components --> Tokens
        Components --> Widgets
        Widgets --> Theme
        Theme --> Tokens
        Theme --> Utils
        Tokens --> Utils
    end
    
    Components -->|Wraps| Shad["shad package"]
    Theme -->|Themes| Shad
```

- **Tokens (`lib/src/tokens/`)**: Immutable design values (`ZamColorTokens`, `ZamTypographyTokens`, `ZamSpacingTokens`, etc.). They hold values and build no widgets.
- **Theme (`lib/src/theme/`)**: Bridges design tokens to the widget tree (`ZamTheme`, `ZamThemeData`, `ZamPreset`) and adapts to `ShadThemeData`.
- **Components (`lib/src/components/`)**: Visual UI primitives (`ZamButton`, `ZamSurface`, `ZamListTile`, `ZamFormField`, `ZamDialog`) built on shad.
- **Shell, text, overlays, controls (`lib/src/shell/`, `text/`, `overlays/`, `controls/`)**: The widgets an app shell, an input, a dialog or a control needs, built on the Flutter widgets layer and on shad. See [Components by library](#components-by-library).
- **Utils (`lib/src/utils/`)**: Standalone mathematical color & geometry utilities (`ZamColorUtils`, `ZamOklchColor`).

## Install

Local development:

```yaml
dependency_overrides:
  zam_ui:
    path: ../zam_ui
```

Git dependency:

```yaml
dependencies:
  zam_ui:
    git:
      url: https://github.com/mikezamayias/zam_ui.git
      ref: v0.5.4
```

`zam_ui` is not on pub.dev. Install it from git with a version tag.
0.4.0 requires Flutter 3.50.0 and Dart 3.14.0.

## Configure

```dart
final ui = ZamThemeData(
  colors: ZamColorTokens.fromSeed(primary: brandColor),
  icons: ZamIconSet(
    info: MyIcons.info,
    success: MyIcons.check,
    warning: MyIcons.warning,
    error: MyIcons.error,
    back: MyIcons.back,
    chevronRight: MyIcons.chevronRight,
  ),
);

ZamApp.router(
  theme: ui,
  darkTheme: ui,
  routerConfig: router,
);
```

`ZamApp` scopes the light or dark `ZamThemeData` for the active brightness.
`themeMode` takes a `ZamThemeMode` (`system`, `light` or `dark`).
It does not set up Material.
By default it navigates with `ZamPageRoute` and scrolls with `ZamScrollBehavior`.
Pass `pageRouteBuilder` or `scrollBehavior` to change either.

### Components by library

All of these come from `package:zam_ui/zam_ui.dart`.

| Library | Widgets and functions |
| --- | --- |
| Shell | `ZamScaffold`, `ZamPageRoute`, `ZamPageTransition`, `ZamScrollBehavior`, `ZamScrollbar` |
| Navigation and layout | `ZamNavigationBar`, `ZamNavigationDestination`, `ZamScreen`, `ZamScreenHeader`, `ZamSectionHeader`, `ZamSurface`, `ZamEmptyState`, `ZamStatTile`, `ZamSkeleton` |
| Lists | `ZamListTile`, `ZamListGroup`, `ZamDivider` |
| Buttons | `ZamButton`, `ZamAsyncButton`, `ZamIconButton`, `ZamFilterPill`, `ZamButtonStyle`, `ZamButtonVariant`, `ZamButtonSize` |
| Text | `ZamTextField`, `ZamSearchField`, `ZamTextSelectionControls`, `ZamSelectionArea` |
| Overlays | `showZamDialog`, `ZamDialog`, `ZamDialogAction`, `ZamDialogSurface`, `showZamSheet`, `ZamSheetSide`, `ZamToast` (`show`, `showCustom`, `hide`), `ZamToaster`, `ZamTooltip` |
| Controls | `ZamPressable`, `ZamTapTarget`, `ZamSpinner`, `ZamProgress`, `ZamCheckbox`, `ZamSwitch`, `ZamSelect`, `ZamSelectOption`, `ZamFormField`, `ZamReorderableList`, `ZamReorderLabels` |
| Platform | `ZamPlatform`, `ZamPlatformMetrics`, `ZamThemeData.platform`, `ZamThemeData.metrics`, `context.zam.platform`, `context.zam.metrics` |
| Palette and roles | `ZamPalette`, `context.zamPalette`, `ZamThemeData.palette`, `ZamThemeData.oled`, the optional roles of `ZamSurfaceColors`, `ZamTypographyTokens.fontFamilyFallback` |

- **Shell**: `ZamScaffold` fills its box, places an optional bottom bar and handles the keyboard inset.
  On Android the bar sits below the body. On iOS it floats over the body, and the body's bottom padding becomes the bar's height, so a `ListView` scrolls under the bar and ends clear of it.
  `ZamPageRoute` slides in under the iOS rules with an edge swipe back, and fades in under the Android rules.
- **Navigation and lists**: `ZamNavigationBar` is a floating capsule on iOS and a Material 3 bar with a pill indicator on Android. Put it in `ZamScaffold.bottomBar`.
  `ZamListGroup` puts `ZamListTile`s on one rounded surface, inset grouped on iOS. `ZamSectionHeader` is the small muted header above such a group, not a card or dialog title.
- **Text**: `ZamTextField` is unstyled, so the app draws the box around it, or passes `framed: true` for the kit's field box.
  It keeps selection handles, a magnifier and the platform edit menu on touch devices.
  `ZamSearchField` is the styled search box on top of it, with a leading search icon, a clear button and a focus ring.
  It takes its icons from the optional `search` and `clear` roles of `ZamIconSet`, and draws a plain cross when `clear` is null.
- **Overlays**: `showZamDialog` fades in without blur by default, and `showZamSheet` builds the sheet frame itself, so the builder returns content only.
  `ZamDialog` with `ZamDialogAction`s is an iOS alert or a Material 3 dialog.
  A toast enters at the top on iOS and at the bottom on Android, where it stays above a `ZamScaffold` bottom bar.
  `ZamToast.showCustom` shows any widget without the kit's padding, border or background.
  `ZamToaster` restores the toaster for a subtree that replaces the `ZamApp` builder child.
- **Controls**: `ZamSwitch` is an iOS switch on iOS and a Material 3 switch on Android, in zam_ui colors.
  `ZamTapTarget` keeps the platform's minimum tap target around a smaller control without changing its drawn size.
  `ZamReorderableList` takes its screen reader wording from `ZamReorderLabels`, because it relies on no localization delegate.
  `ZamPressable` has no semantics label or role, so callers add their own.
  `ZamSelect` picks one `ZamSelectOption` from a list that opens below the field, and its `value` stays the source of truth.
- **Palette and roles**: `ZamPalette` resolves every role to a non-null color for one brightness.
  `primaryText` reaches 4.5:1 on the background and the card by default, and fields, select triggers, search fields and filter pills edge in `mutedControl`, which reaches 3:1.
  The optional `ZamSurfaceColors` roles resolve to the values `ZamApp` computed in 0.3.0 when left null, except `primaryText`, which 0.5.0 derives to reach 4.5:1.

### Icons, dates and animations

`zam_ui` no longer re-exports `lucide_icons_flutter`, `intl` or `flutter_animate`.
Apps that use them add them to their own `pubspec.yaml` and import them directly.

### shad

`zam_ui` does not re-export `shad`, and apps no longer need it.
`zam_ui` adds no localization delegate of its own.
`ZamApp` relies on shad's delegate and the widgets delegate, and components that need app wording take labels as parameters.
`ZamTheme.shadOf` stays for an app that still imports `shad` itself.
Such an app adds `shad: ">=1.0.2 <1.1.0"` to its own `pubspec.yaml`.

### Fonts

`zam_ui` declares Open Runde in its own `pubspec.yaml`, in Regular (400) and SemiBold (600), and every type role uses it.
Apps declare no font.
Open Runde is licensed under the SIL Open Font License 1.1, in `assets/fonts/open_runde/OFL.txt`.
The build adds that license to every app's NOTICES, so the app's license page lists it as "Open Runde".
The type scale and the platform rules are in [docs/PLATFORM.md](docs/PLATFORM.md).

### Brand Presets

Implement the `ZamPreset` interface to define type-safe brand configurations
for your app:

```dart
class MyAppPreset implements ZamPreset {
  const MyAppPreset();

  @override
  String get name => 'My App';

  @override
  ZamThemeData get light => ZamThemeData(
    colors: ZamColorTokens.fromSeed(primary: brandColor),
    icons: myIcons,
  );

  @override
  ZamThemeData get dark => light;
}
```

Then use the preset to configure `ZamApp`:

```dart
const preset = MyAppPreset();

ZamApp.router(
  theme: preset.light,
  darkTheme: preset.dark,
  routerConfig: router,
);
```

### App tokens

Tokens that `zam_ui` does not model, such as a brand accent or a set of category colors, go in a `ZamThemeExtension`.
Each `ZamThemeData` carries its own instances, so the light and dark themes hold their own values and widgets read the ones for the active brightness.

```dart
class BrandTokens extends ZamThemeExtension<BrandTokens> {
  const BrandTokens({required this.gold});

  final Color gold;

  @override
  BrandTokens copyWith({Color? gold}) => BrandTokens(gold: gold ?? this.gold);

  @override
  BrandTokens lerp(BrandTokens? other, double t) {
    if (other == null) return this;
    return BrandTokens(gold: Color.lerp(gold, other.gold, t)!);
  }

  @override
  bool operator ==(Object other) => other is BrandTokens && other.gold == gold;

  @override
  int get hashCode => gold.hashCode;
}

ZamApp.router(
  theme: preset.light.copyWith(
    extensions: const [BrandTokens(gold: Color(0xFFB8860B))],
  ),
  darkTheme: preset.dark.copyWith(
    extensions: const [BrandTokens(gold: Color(0xFFFFD700))],
  ),
  routerConfig: router,
);

final gold = context.zamExtension<BrandTokens>()?.gold;
```

`ZamThemeData(extensions: ...)` takes at most one extension per type, and `copyWith(extensions: ...)` replaces the whole set.
`ZamThemeData.extension<T>()` and `context.zamExtension<T>()` return null when the theme has no extension of that type.
Override `==` and `hashCode` so a theme with equal tokens counts as unchanged.

## Upgrading from 0.5.3

No API was added, removed or renamed.
These behave differently:

- On Android 8 to 14 `ZamApp` fills the system navigation bar with the page background of the active theme instead of leaving it transparent, with icons that read on it.
  A transparent bar showed the window background from the app's `styles.xml`, which follows the phone's light or dark mode, so a dark app on a light phone got light icons on a near-white bar.
  Android 15 and later ignore the bar color and draw the app behind it, as before.
  A screen that needs another bar still wraps itself in its own `AnnotatedRegion<SystemUiOverlayStyle>`.
- Under the Android rules a `ZamDialog` with an icon keeps its message at the leading edge and centers only the icon and the title, as M3 does.
  In 0.5.3 it centered the message too.

## Upgrading from 0.5.2

No API was added, removed or renamed.
These behave differently:

- Under the Android rules a `ZamScreenHeader` whose title and subtitle outgrow the 64 bar keeps 18 above the title and below the subtitle, so the grown bar is 36 taller than its text.
  A header whose text fits the 64 bar keeps it, as one without a subtitle or with a one-line subtitle does at the default text size.
- Under the iOS rules `ZamPageRoute` dims the page below only while a page slides in or out and during the back swipe.
  In 0.5.2 the dim, black at 0.1, stayed under every settled page, so a page that paints no background of its own looked about 10 percent darker, and now it shows the background behind the navigator.
  An app that painted its own background only to hide the dim can drop it.

## Upgrading from 0.5.1

No API was added, removed or renamed.
These behave differently:

- `ZamDialogAction` labels lower the text scale only as far as their widest word fits, as `ZamDialog` titles and messages do, so an app's own fitting around them can go.
- The iOS `ZamNavigationBar` draws its shadow only outside the capsule, so the capsule's fill and highlight no longer darken under it.
  The active label and icon reach 4.5:1 on the drawn pixels, and their color can move by a step for some accents.

`ZamScreenHeader.subtitle` already sets a subtitle under the title on both platforms, inside the Android bar, so an app that draws its own subtitle below the header can pass it there instead.

## Upgrading from 0.5.0

No API was removed or renamed.
These behave differently:

- `showZamDialog` and `showZamSheet` dim with the platform scrim, `ZamPlatformMetrics.modalBarrierColor`, instead of black at 0.8: black at 0.2 in light and 0.48 in dark on iOS, and black at 0.32 on Android.
  `barrierColor` is now nullable, and passing a color still replaces the scrim.
- `ZamToast.showCustom` adds `offset` to the toast's placement instead of replacing it.
  A bottom toast always clears the safe area, the `ZamScaffold` bottom bar and the keyboard, and a top toast the status bar.
  An app that passed an offset to clear the bar or the keyboard itself drops it, and an app that keeps one passes only the extra distance.
- `ZamDialog`, `ZamToastContent`, `ZamListTile`, `ZamSectionHeader` and `ZamScreenHeader` lower the text scale of a title, message, subtitle or `Text` description only as far as its widest word fits its width, never below the default size.
  An app's own whole-word fitting around these texts can go.
- `ZamNavigationBar` labels shrink to fit their slot, down to the default size, before they end in an ellipsis.
- A selected `ZamFilterPill` fills with the accent control color, moved to reach 3:1 on the background and the card, with a black or white label, instead of the faint `secondary` fill.
- Under the iOS rules the `ZamSwitch` on-track moves the accent control color until it reaches 3:1 on the page and the off-track and the white thumb reaches 3:1 on it.
- The `ZamSearchField` text field's semantics node covers the whole field, at least `metrics.minTapTarget` tall.

## Upgrading from 0.4

Breaking changes:

- `ZamTypographyTokens` takes only `fontFamily` and `fontFamilyFallback`, and `fontFamily` defaults to Open Runde.
  The size, line-height and weight parameters and `monoFontFamily` are removed, because the platform sets the type scale.
- `ZamTypographyTokens.regular` and `ZamTypographyTokens.semibold` are now static constants, and `medium`, `bold`, `extraBold` and `light` are removed.
  Use `regular` (400) or `semibold` (600), the only two weights the kit draws.
- The roles `display`, `screenTitle`, `emptyTitle`, `bodyLarge`, `bodySmall`, `monoCaption` and `monoCaps` are removed.
  Replace `display` and `screenTitle` with `largeTitle`, `emptyTitle` with `title`, `bodyLarge` with `body` and `bodySmall` with `subhead`.
  Replace `monoCaption` and `monoCaps` with `caption`, and set a monospace family on the style yourself where you need one.
- `title()` now returns the larger role, 22 on iOS and 24 on Android, that `emptyTitle` was.
  Replace a 0.4 `title()` call with `headline()`.
- The remaining roles change size per platform, and `label` and `caption` grow: [docs/PLATFORM.md](docs/PLATFORM.md#type-scale) lists every size.
- `zam_ui` bundles Open Runde, so apps remove their own font declarations and the `fontFamily` they passed to `ZamTypographyTokens`.
  An app that keeps its own font passes `ZamTypographyTokens(fontFamily: ...)`, and still gets the platform sizes and the two weights.
- `ZamThemeData.typography` is optional, and the `typography` getter now returns the tokens bound to the theme's platform.
  `ZamThemeData` adds `platform`, `platformOverride` and `metrics`, and `copyWith` takes `platform`.
- Every component follows `ZamThemeData.platform`, which is `ZamPlatform.current` unless pinned, so the same code lays out differently on iOS and Android.
  Pin `ZamThemeData(platform: ZamPlatform.ios)` in tests and goldens that compare sizes.
- `ZamScreenHeader.padding` defaults to none instead of `insets.screenHeader`, because the header keeps the platform's edge insets itself.
  The header is now a 44 iOS top bar with a large title below it, or a 64 Material 3 top app bar with the title in it, and `compact` only applies under the iOS rules.
- `ZamSectionHeader` is now a small muted header above a grouped list, in `footnote` on iOS and `label` on Android.
  For a card, dialog or sheet title, use `Text` in the `headline` or `title` role instead.
- `ZamCheckbox`, `ZamButton`, `ZamIconButton` and `ZamFilterPill` take a hit area of at least `metrics.minTapTarget` (44 on iOS, 48 on Android) in layout.
  A row that sized its own tap area around a checkbox grows, so remove the extra padding.
- `ZamButton` heights follow the platform: small 28, medium 44 and large 50 on iOS, and 32, 40 and 56 on Android.
- `ZamIconButton.size` is the drawn button's width and height, and the hit area stays at least the minimum tap target.
  Its default is 44 on iOS and 40 on Android, where it was the 44 tap target on every platform.
- `ZamToast.show` and `ZamToast.showCustom` default `alignment` to `metrics.toastAlignment`, the top on iOS and the bottom on Android, instead of the bottom on every platform.
  Pass `alignment` to keep one position.
- `ZamDialog` is an iOS alert or a Material 3 dialog, and its actions should be `ZamDialogAction`s.
  A plain `ZamButton` in `actions` still works but does not take the platform's action form.
  List the cancel action first.
  `ZamDialogSurface.minWidth` is removed, so read `metrics.dialogMinWidth`, and the surface is a fixed 270 wide on iOS.
- The deprecated aliases are removed.
  The numeric `ZamSpacingTokens` getters such as `spacing.sixteen` become `spacing(n)` or a named step such as `spacing.md`.
  `ZamButtonSize.sm`, `regular` and `lg` become `small`, `medium` and `large`.
- `ZamTextField` draws nothing by default as before, and `framed: true` draws the kit's field box.
  Its text uses the `body` role, 17 on iOS and 16 on Android.
- `palette.primaryText` defaults to the primary color with its lightness moved just far enough to reach 4.5:1 on the background and the card, instead of the raw primary.
  Set `ZamSurfaceColors.primaryText` to keep an exact color.
- Framed text fields, `ZamSelect`, `ZamSearchField` and `ZamFilterPill` edge in `palette.mutedControl` instead of `palette.border`.
- `ZamMaterial` and `package:zam_ui/material.dart` are removed.
  An app that still uses Material widgets wraps them in its own `Material` and `Theme`.
- `ZamPressable` draws the platform's press feedback: the content dims to 0.4 on iOS, and a state layer covers it on Android.
  Every kit component that reacts to a press uses it.
- `ZamScaffold` floats `bottomBar` over the body under the iOS rules, and the body's `MediaQuery` bottom padding becomes the bar's height.
  A body that placed content at the very bottom now sits under the bar, so pad it by `MediaQuery.paddingOf(context).bottom`.
- `ZamScreen(scrollable: true)` pads its end by the bottom safe area.
- `ZamListTile` shows a chevron under the iOS rules on a row with `onTap` and no `trailing`, and its row heights and padding follow the platform.
- `ZamDivider` defaults to one physical pixel on iOS.
- `ZamPageRoute`, `ZamScrollBehavior` and the selection controls of `ZamTextField` and `ZamSelectionArea` follow the theme's platform instead of `defaultTargetPlatform`.
  When the platform asks to reduce motion, pages and sheets appear and leave at once.
- `ZamApp` sets the system bar style for the active brightness: transparent bars, with dark icons on a light theme and light icons on a dark one.
  It overrides a style an app set with `SystemChrome.setSystemUIOverlayStyle`, so wrap a screen in an `AnnotatedRegion<SystemUiOverlayStyle>` to change it.

## Upgrading from 0.3.0

Breaking changes:

- Requires Flutter 3.50.0 and Dart 3.14.0.
- `ZamApp` no longer sets up Material and no longer uses `MaterialPageRoute`.
  `ZamMaterial` bridged Material widgets until its removal in 0.5.0.
- `ZamApp.themeMode` takes a `ZamThemeMode` instead of Material's `ThemeMode`.
- `ZamApp` sets a root `DefaultTextStyle` from the theme, so an unstyled `Text` now uses the theme font and its fallback instead of the platform font.
- `ZamApp` scrolls with `ZamScrollBehavior` by default, which draws a `ZamScrollbar` on every platform except Android and Fuchsia.
  Pass your own `scrollBehavior` to change it.
- The `ZamX = ShadX` typedefs are removed: `ZamBadge`, `ZamBorder`, `ZamCalendar`, `ZamCard`, `ZamColorScheme`, `ZamDecoration`, `ZamDialogVariant`, `ZamInput`, `ZamInputOTP`, `ZamInputOTPGroup`, `ZamInputOTPSlot`, `ZamRadio`, `ZamRawDialog`, `ZamSheet`, `ZamSlider`, `ZamSliderController`, `ZamSonner`, `ZamSwitch`, `ZamTab`, `ZamTabs` and `ZamTextTheme`, together with `ZamResolvedColorScheme`, `ZamResolvedTheme` and `ZamResolvedThemeData`.
  Import `package:shad/shad.dart` for these, or move to the new widgets.
- `ZamCheckbox`, `ZamProgress`, `ZamSheetSide` and `ZamTooltip` keep their names but are new `zam_ui` widgets and types, no longer typedefs of the shad ones.
- `showZamDialog` loses `variant`, `animateIn`, `animateOut` and `anchorPoint`, and it enters with a fade and no blur.
  `showZamSheet` loses `shape`, `animateIn`, `animateOut` and `anchorPoint`, takes a `ZamSheetSide`, and builds the sheet frame itself.
  Both default `barrierLabel` to shad's localized "Dismiss".

Each optional palette role resolves to its 0.3.0 value when left alone, except `primaryText` from 0.5.0.

## Continuous integration

CI runs by hand on a self-hosted runner, against protected `main` only.
Pull requests are not tested automatically.
The workflow has no secrets, writes nothing to the repository, and refuses any branch other than `main`.

## Verify

The authoritative SDK contract is [`.github/toolchain.json`](.github/toolchain.json).
Verification fails before dependency resolution unless the selected Flutter SDK and its Flutter-owned Dart SDK match that contract exactly.

```bash
ruby scripts/verify_toolchain.rb .github/toolchain.json
ruby test/workflow_policy_test.rb
actionlint .github/workflows/main.yaml
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
dart run scripts/check_design_tokens.dart --self-test
dart run scripts/check_design_tokens.dart
flutter test --coverage
```
