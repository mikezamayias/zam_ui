import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

const _fallback = ['Fallback Arabic', 'Fallback Emoji'];

const _withFallback = ZamTypographyTokens(
  fontFamily: 'Test Sans',
  fontFamilyFallback: _fallback,
);

final Set<FontWeight> _allowedWeights = {FontWeight.w400, FontWeight.w600};

final Map<String, TextStyle Function(ZamTypographyTokens, BuildContext)>
_roles = {
  'largeTitle': (t, c) => t.largeTitle(c),
  'title': (t, c) => t.title(c),
  'headline': (t, c) => t.headline(c),
  'body': (t, c) => t.body(c),
  'subhead': (t, c) => t.subhead(c),
  'footnote': (t, c) => t.footnote(c),
  'caption': (t, c) => t.caption(c),
  'label': (t, c) => t.label(c),
};

// Size, line height and weight of each role. iOS: Apple's HIG text styles at
// the default Large size. Android: Flutter's M3 2021 type scale.
const _scale = <ZamPlatform, Map<String, (double, double, FontWeight)>>{
  ZamPlatform.ios: {
    'largeTitle': (34, 41, FontWeight.w600),
    'title': (22, 28, FontWeight.w600),
    'headline': (17, 22, FontWeight.w600),
    'body': (17, 22, FontWeight.w400),
    'subhead': (15, 20, FontWeight.w400),
    'footnote': (13, 18, FontWeight.w400),
    'caption': (12, 16, FontWeight.w400),
    'label': (15, 20, FontWeight.w600),
  },
  ZamPlatform.android: {
    'largeTitle': (28, 36, FontWeight.w600),
    'title': (24, 32, FontWeight.w600),
    'headline': (16, 24, FontWeight.w600),
    'body': (16, 24, FontWeight.w400),
    'subhead': (14, 20, FontWeight.w400),
    'footnote': (12, 16, FontWeight.w400),
    'caption': (12, 16, FontWeight.w400),
    'label': (14, 20, FontWeight.w600),
  },
};

// Reads every role of [theme] inside a ZamApp.
Future<Map<String, TextStyle>> _stylesOf(
  WidgetTester tester,
  ZamThemeData theme,
) async {
  late Map<String, TextStyle> styles;
  await tester.pumpApp(
    Builder(
      builder: (context) {
        styles = {
          for (final MapEntry(:key, :value) in _roles.entries)
            key: value(context.zam.typography, context),
        };
        return const SizedBox();
      },
    ),
    theme: theme,
  );
  return styles;
}

void main() {
  group('ZamTypographyTokens type scale', () {
    for (final platform in ZamPlatform.values) {
      testWidgets('follows the ${platform.name} scale', (tester) async {
        final styles = await _stylesOf(
          tester,
          testTheme.copyWith(platform: platform),
        );

        for (final MapEntry(key: role, value: (size, line, weight))
            in _scale[platform]!.entries) {
          final style = styles[role]!;
          expect(style.fontSize, size, reason: role);
          expect(style.height! * style.fontSize!, closeTo(line, 1e-9));
          expect(style.fontWeight, weight, reason: role);
        }
      });
    }

    test('unbound tokens follow the current platform', () {
      final ios = const ZamTypographyTokens().forPlatform(ZamPlatform.ios);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(
          const ZamTypographyTokens().toShadTextTheme().p,
          ios.toShadTextTheme().p,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('ZamTypographyTokens weights', () {
    for (final platform in ZamPlatform.values) {
      testWidgets('every role is Regular or SemiBold on ${platform.name}', (
        tester,
      ) async {
        final styles = await _stylesOf(
          tester,
          testTheme.copyWith(platform: platform),
        );
        final tokens = testTheme.typography.forPlatform(platform);
        final shadText = tokens.toShadTextTheme();
        final shadStyle = tokens.toShadStyle();

        final weights = {
          for (final style in styles.values) style.fontWeight,
          for (final style in [
            shadText.h1Large,
            shadText.h1,
            shadText.h2,
            shadText.h3,
            shadText.h4,
            shadText.p,
            shadText.blockquote,
            shadText.table,
            shadText.list,
            shadText.lead,
            shadText.large,
            shadText.small,
            shadText.muted,
          ])
            style.fontWeight,
          for (final role in [
            shadStyle.title,
            shadStyle.label,
            shadStyle.body,
            shadStyle.caption,
            shadStyle.overline,
            shadStyle.field,
          ])
            role.fontWeight,
        };
        expect(weights.difference(_allowedWeights), isEmpty);
      });
    }

    test('no source file names another weight', () {
      // FontWeight.w400 and w600 only, through the two tokens.
      final other = RegExp(
        r'FontWeight\.(w[1-35789]00|bold|normal)|fontWeight:\s*FontWeight\.w[45]',
      );
      final offenders = <String>[
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              other.hasMatch(file.readAsStringSync()))
            file.path,
      ];
      expect(offenders, isEmpty);
    });

    for (final platform in ZamPlatform.values) {
      testWidgets('rendered kit text is Regular or SemiBold on '
          '${platform.name}', (tester) async {
        await tester.pumpApp(
          SingleChildScrollView(
            child: Column(
              children: [
                for (final variant in ZamButtonVariant.values)
                  ZamButton(
                    label: 'Button',
                    variant: variant,
                    onPressed: () {},
                  ),
                ZamFilterPill(label: 'Pill', selected: true, onTap: () {}),
                const ZamFormField(
                  label: 'Label',
                  description: 'Description',
                  error: 'Error',
                  isRequired: true,
                  child: SizedBox(),
                ),
                const ZamListTile(title: 'Title', subtitle: 'Subtitle'),
                const ZamSectionHeader(title: 'Section', subtitle: 'Below'),
                const ZamScreenHeader(title: 'Screen', subtitle: 'Below'),
                const ZamEmptyState(
                  icon: IconData(0xe88e, fontFamily: 'TestIcons'),
                  title: 'Empty',
                  message: 'Nothing here',
                ),
                const ZamStatTile(label: 'Label', value: '42'),
                ZamToastContent(
                  style: testTheme.toastStyle(
                    Brightness.light,
                    ZamToastVariant.info,
                  ),
                  title: 'Toast',
                  description: const Text('Details'),
                ),
                const ZamDialog(title: 'Dialog', message: 'Message'),
                ZamSelect<int>(
                  options: const [ZamSelectOption(value: 1, label: 'One')],
                  value: 1,
                  onChanged: (_) {},
                ),
                const ZamSearchField(
                  semanticsLabel: 'Search',
                  clearSemanticsLabel: 'Clear',
                  placeholderText: 'Search',
                ),
              ],
            ),
          ),
          theme: testTheme.copyWith(platform: platform),
        );

        final weights = <FontWeight>{};
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          paragraph.text.visitChildren((span) {
            // A span without a weight renders the regular weight.
            weights.add(span.style?.fontWeight ?? FontWeight.w400);
            return true;
          });
        }
        expect(weights, isNotEmpty);
        expect(weights.difference(_allowedWeights), isEmpty);
      });
    }
  });

  group('ZamTypographyTokens font', () {
    test('defaults to the package font', () {
      expect(ZamTypographyTokens.openRunde, 'packages/zam_ui/Open Runde');
      expect(
        const ZamTypographyTokens().fontFamily,
        ZamTypographyTokens.openRunde,
      );
      final theme = ZamThemeData(
        colors: testTheme.colors,
        icons: testTheme.icons,
      );
      expect(theme.typography.fontFamily, ZamTypographyTokens.openRunde);
      expect(
        ZamThemeData.fallback().typography.toShadTextTheme().family,
        ZamTypographyTokens.openRunde,
      );
    });

    testWidgets('ZamApp gives unstyled text the package font', (
      tester,
    ) async {
      await tester.pumpWidget(const ZamApp(home: Text('plain')));

      final style = DefaultTextStyle.of(
        tester.element(find.text('plain')),
      ).style;
      expect(style.fontFamily, ZamTypographyTokens.openRunde);
    });

    test('the package bundles Open Runde in Regular and SemiBold', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      // The package under test is the root package, so its own font has no
      // `packages/zam_ui/` prefix here. Apps see the prefixed family.
      final manifest = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List<dynamic>;
      final family =
          manifest.cast<Map<String, dynamic>>().singleWhere(
                (entry) => entry['family'] == 'Open Runde',
              )['fonts']
              as List<dynamic>;
      final faces = {
        for (final face in family.cast<Map<String, dynamic>>())
          face['weight']: face['asset'],
      };

      expect(faces, {
        400: 'assets/fonts/open_runde/OpenRunde-Regular.otf',
        600: 'assets/fonts/open_runde/OpenRunde-Semibold.otf',
      });
      for (final asset in faces.values) {
        final bytes = await rootBundle.load(asset as String);
        expect(bytes.lengthInBytes, greaterThan(0));
      }
      expect(File('assets/fonts/open_runde/OFL.txt').existsSync(), isTrue);
    });
  });

  group('ZamTypographyTokens.fontFamilyFallback', () {
    test('defaults to empty', () {
      expect(const ZamTypographyTokens().fontFamilyFallback, isEmpty);
    });

    test('takes part in equality', () {
      const same = ZamTypographyTokens(
        fontFamily: 'Test Sans',
        fontFamilyFallback: ['Fallback Arabic', 'Fallback Emoji'],
      );

      expect(same, _withFallback);
      expect(same.hashCode, _withFallback.hashCode);
      expect(
        const ZamTypographyTokens(fontFamily: 'Test Sans'),
        isNot(_withFallback),
      );
    });

    test('toShadTextTheme applies the family and fallback to every style', () {
      final text = _withFallback.toShadTextTheme();

      expect(text.family, 'Test Sans');
      for (final style in [
        text.h1Large,
        text.h1,
        text.h2,
        text.h3,
        text.h4,
        text.p,
        text.blockquote,
        text.table,
        text.list,
        text.lead,
        text.large,
        text.small,
        text.muted,
      ]) {
        expect(style.fontFamilyFallback, _fallback);
        expect(style.fontFamily, 'Test Sans');
      }
    });

    test('toShadTextTheme without a fallback leaves it null', () {
      final text = const ZamTypographyTokens(
        fontFamily: 'Test Sans',
      ).toShadTextTheme();

      expect(text.p.fontFamilyFallback, isNull);
      expect(text.h1.fontFamilyFallback, isNull);
    });

    testWidgets('every role applies the fallback', (tester) async {
      final styles = await _stylesOf(
        tester,
        testTheme.copyWith(typography: _withFallback),
      );

      for (final style in styles.values) {
        expect(style.fontFamilyFallback, _fallback);
      }
    });

    testWidgets('ZamApp gives unstyled text the fallback', (tester) async {
      await tester.pumpApp(
        const Text('plain'),
        theme: testTheme.copyWith(typography: _withFallback),
      );

      final style = DefaultTextStyle.of(
        tester.element(find.text('plain')),
      ).style;
      expect(style.fontFamily, 'Test Sans');
      expect(style.fontFamilyFallback, _fallback);
    });
  });
}
