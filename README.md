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
      ref: v0.4.4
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
