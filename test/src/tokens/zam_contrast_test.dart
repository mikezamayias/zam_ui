import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

/// Seeds across the hue circle and the lightness range: the test theme's
/// blue, a violet, a red, a dark teal, an amber, a light teal and a near
/// black, so some fail 4.5:1 in light and others in dark as they are.
const _seeds = [
  Color(0xFF2F55BF),
  Color(0xFF7C3AED),
  Color(0xFFDC2626),
  Color(0xFF0F766E),
  Color(0xFFF59E0B),
  Color(0xFF14B8A6),
  Color(0xFF111827),
];

const List<(String, Brightness, bool)> _modes = [
  ('light', Brightness.light, false),
  ('dark', Brightness.dark, false),
  ('OLED', Brightness.dark, true),
];

ZamPalette _palette(Color seed, Brightness brightness, {required bool oled}) =>
    testTheme
        .copyWith(
          colors: ZamColorTokens.fromSeed(primary: seed),
          oled: oled,
        )
        .palette(brightness);

double _contrast(Color a, Color b) => ZamColorUtils.contrastRatio(a, b);

/// The hue of [color], in degrees. OKLCH keeps its hue exactly, and the HSV
/// hue it maps to moves only a few degrees with lightness.
double _hue(Color color) => HSVColor.fromColor(color).hue;

void main() {
  group('accent text contrast', () {
    for (final seed in _seeds) {
      for (final (name, brightness, oled) in _modes) {
        final hex = seed.toARGB32().toRadixString(16);
        test('primaryText reaches 4.5:1 for $hex in $name', () {
          final palette = _palette(seed, brightness, oled: oled);
          expect(
            _contrast(palette.primaryText, palette.background),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrast(palette.primaryText, palette.card),
            greaterThanOrEqualTo(4.5),
          );
        });

        test('primaryText keeps the hue of $hex in $name', () {
          final palette = _palette(seed, brightness, oled: oled);
          final saturated = HSVColor.fromColor(seed).saturation > 0.2;
          if (!saturated) return;
          final diff = (_hue(palette.primaryText) - _hue(seed)).abs() % 360;
          expect(diff > 180 ? 360 - diff : diff, lessThan(8));
        });
      }
    }

    test('a primary that already reaches 4.5:1 is the text color', () {
      final palette = _palette(
        const Color(0xFF2F55BF),
        Brightness.light,
        oled: false,
      );
      expect(palette.primaryText, const Color(0xFF2F55BF));
    });

    test('an explicit primaryText is kept', () {
      final base = ZamColorTokens.fromSeed(primary: const Color(0xFFF59E0B));
      final light = base.light;
      final colors = ZamColorTokens(
        primary: base.primary,
        light: ZamSurfaceColors(
          background: light.background,
          foreground: light.foreground,
          card: light.card,
          muted: light.muted,
          mutedForeground: light.mutedForeground,
          border: light.border,
          input: light.input,
          destructive: light.destructive,
          primaryText: const Color(0xFF123456),
        ),
        dark: base.dark,
        oled: base.oled,
      );
      expect(
        testTheme
            .copyWith(colors: colors)
            .palette(Brightness.light)
            .primaryText,
        const Color(0xFF123456),
      );
    });
  });

  group('control boundary contrast', () {
    for (final seed in _seeds.take(2)) {
      for (final (name, brightness, oled) in _modes) {
        test('mutedControl reaches 3:1 on the surfaces in $name', () {
          final palette = _palette(seed, brightness, oled: oled);
          for (final surface in [
            palette.background,
            palette.card,
            palette.muted,
          ]) {
            expect(
              _contrast(palette.mutedControl, surface),
              greaterThanOrEqualTo(3),
            );
          }
        });
      }
    }

    Color edgeOf(WidgetTester tester, Finder control) {
      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(of: control, matching: find.byType(DecoratedBox)),
      );
      for (final box in boxes) {
        final decoration = box.decoration;
        if (decoration is BoxDecoration && decoration.border is Border) {
          return (decoration.border! as Border).top.color;
        }
      }
      throw StateError('No edge found.');
    }

    for (final (name, brightness, oled) in _modes) {
      final mode = brightness == Brightness.light
          ? ZamThemeMode.light
          : ZamThemeMode.dark;
      final theme = testTheme.copyWith(oled: oled);
      final palette = theme.palette(brightness);

      testWidgets('fields, search fields and pills edge at 3:1 in $name', (
        tester,
      ) async {
        await tester.pumpWidget(
          ZamApp(
            theme: theme,
            darkTheme: theme,
            themeMode: mode,
            home: ZamScaffold(
              body: Column(
                children: [
                  const ZamTextField(placeholderText: 'Note', framed: true),
                  const ZamSearchField(
                    semanticsLabel: 'Search',
                    clearSemanticsLabel: 'Clear',
                  ),
                  ZamFilterPill(label: 'Pill', selected: false, onTap: () {}),
                ],
              ),
            ),
          ),
        );

        for (final control in [
          find.byType(ZamTextField),
          find.byType(ZamSearchField),
          find.byType(ZamFilterPill),
        ]) {
          final edge = edgeOf(tester, control);
          expect(edge, palette.mutedControl);
          expect(
            _contrast(edge, palette.background),
            greaterThanOrEqualTo(3),
          );
          expect(_contrast(edge, palette.card), greaterThanOrEqualTo(3));
        }
      });
    }
  });

  group('navigation bar', () {
    for (final platform in ZamPlatform.values) {
      for (final (name, brightness, oled) in _modes) {
        testWidgets('the active label reaches 4.5:1 on ${platform.name} in '
            '$name', (tester) async {
          final theme = testTheme.copyWith(platform: platform, oled: oled);
          final palette = theme.palette(brightness);
          await tester.pumpWidget(
            ZamApp(
              theme: theme,
              darkTheme: theme,
              themeMode: brightness == Brightness.light
                  ? ZamThemeMode.light
                  : ZamThemeMode.dark,
              home: ZamScaffold(
                body: const SizedBox.expand(),
                bottomBar: ZamNavigationBar(
                  selectedIndex: 0,
                  onSelected: (_) {},
                  destinations: const [
                    ZamNavigationDestination(
                      icon: Icon(IconData(0xe88a)),
                      label: 'Home',
                    ),
                    ZamNavigationDestination(
                      icon: Icon(IconData(0xe8b6)),
                      label: 'Search',
                    ),
                  ],
                ),
              ),
            ),
          );

          final label = tester.widget<Text>(find.text('Home')).style!.color!;
          // What the label sits on: the iOS highlight over the translucent
          // capsule, or the Android bar's card.
          final opacities = theme.opacities;
          final behind = platform == ZamPlatform.ios
              ? Color.alphaBlend(
                  opacities.apply(palette.foreground, opacities.pressed),
                  Color.alphaBlend(
                    opacities.apply(palette.card, opacities.high),
                    palette.background,
                  ),
                )
              : palette.card;
          expect(_contrast(label, behind), greaterThanOrEqualTo(4.5));
        });
      }
    }
  });
}
