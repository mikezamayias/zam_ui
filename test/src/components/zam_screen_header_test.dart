import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/pump_app.dart';

const _screen = Size(390, 844);
const _bar = ValueKey<String>('zam-screen-header-bar');
const _long =
    'A considerably long title that must wrap instead of overflowing the bar';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required ZamPlatform platform,
  double textScale = 1,
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(child: child),
        ),
      ),
    ),
    theme: testTheme.copyWith(platform: platform),
  );
}

TextStyle _style(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

Rect _glyphs(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final local = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )
      .map((box) => box.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  return local.shift(paragraph.localToGlobal(Offset.zero));
}

Finder _back() => find.ancestor(
  of: find.byIcon(testTheme.icons.back),
  matching: find.byType(ZamPressable),
);

Widget _trailing() => ZamIconButton(
  icon: const Text('+'),
  semanticLabel: 'Add',
  onPressed: () {},
);

void main() {
  group('ZamScreenHeader on iOS', () {
    const platform = ZamPlatform.ios;
    const metrics = ZamPlatformMetrics.ios;

    testWidgets('puts a 44 bar above a leading large title', (tester) async {
      await _pump(
        tester,
        ZamScreenHeader(title: 'Inbox', onBack: () {}, trailing: _trailing()),
        platform: platform,
      );

      final bar = tester.getRect(find.byKey(_bar));
      expect(bar.height, metrics.topBarHeight);
      expect(
        tester.getSize(find.byType(ZamScreenHeader)).height,
        metrics.largeTitleTopBarHeight,
      );
      final title = tester.getRect(find.text('Inbox'));
      expect(title.top, greaterThanOrEqualTo(bar.bottom));
      expect(title.left, 16);
      expect(_style(tester, 'Inbox').fontSize, 34);
      // The bar holds the back control and the trailing action.
      expect(tester.getRect(_back()).left, 8);
      expect(tester.getRect(_back()).center.dy, bar.center.dy);
      expect(
        tester.getRect(find.byType(ZamIconButton)).right,
        _screen.width - 16,
      );
    });

    testWidgets('shows the back label next to the chevron in the accent', (
      tester,
    ) async {
      await _pump(
        tester,
        ZamScreenHeader(title: 'Inbox', onBack: () {}, backLabel: 'Mail'),
        platform: platform,
      );
      final accent = testTheme.palette(Brightness.light).primaryText;

      expect(find.text('Mail'), findsOneWidget);
      expect(_style(tester, 'Mail').color, accent);
      expect(_style(tester, 'Mail').fontSize, 17);
      expect(
        tester.getSize(find.byIcon(testTheme.icons.back)),
        Size.square(metrics.topBarIconSize),
      );
      expect(tester.getSize(_back()).height, metrics.minTapTarget);
    });

    testWidgets('sets a compact title in the title role', (tester) async {
      await _pump(
        tester,
        const ZamScreenHeader(title: 'Inbox', compact: true),
        platform: platform,
      );

      expect(_style(tester, 'Inbox').fontSize, 22);
    });
  });

  group('ZamScreenHeader on Android', () {
    const platform = ZamPlatform.android;
    const metrics = ZamPlatformMetrics.android;

    testWidgets('is a 64 top app bar with a leading title', (tester) async {
      await _pump(
        tester,
        ZamScreenHeader(title: 'Inbox', onBack: () {}, trailing: _trailing()),
        platform: platform,
      );

      expect(
        tester.getSize(find.byType(ZamScreenHeader)).height,
        metrics.topBarHeight,
      );
      // The 48 back button sits centered in the 56 leading slot, and the
      // title starts 16 after it.
      final back = tester.getRect(_back());
      expect(back.size, Size.square(metrics.minTapTarget));
      expect(back.left, 4);
      expect(tester.getRect(find.text('Inbox')).left, 72);
      expect(_style(tester, 'Inbox').fontSize, 24);
      expect(
        tester.getSize(find.byIcon(testTheme.icons.back)),
        Size.square(metrics.topBarIconSize),
      );
      expect(
        tester.getRect(find.byType(ZamIconButton)).right,
        _screen.width - 4,
      );
    });

    testWidgets('starts the title at 16 without a back control', (
      tester,
    ) async {
      await _pump(
        tester,
        const ZamScreenHeader(title: 'Inbox'),
        platform: platform,
      );

      expect(tester.getRect(find.text('Inbox')).left, 16);
    });

    testWidgets('shows the back arrow without a label', (tester) async {
      await _pump(
        tester,
        ZamScreenHeader(title: 'Inbox', onBack: () {}),
        platform: platform,
      );

      expect(find.text('Back'), findsNothing);
    });

    testWidgets('ignores compact, as the app bar always uses the title role', (
      tester,
    ) async {
      await _pump(
        tester,
        const ZamScreenHeader(title: 'Inbox', compact: true),
        platform: platform,
      );

      expect(_style(tester, 'Inbox').fontSize, 24);
    });

    // _AppBarDefaultsM3 centers its 28 tall titleLarge in the 64 bar.
    const grownPadding = 18.0;
    const oneLine = 'Account';
    const twoLines =
        'Choose how your journal is locked and where its key is kept safe';

    testWidgets('keeps the 64 bar with a one-line subtitle', (tester) async {
      await _pump(
        tester,
        ZamScreenHeader(title: 'Inbox', subtitle: oneLine, onBack: () {}),
        platform: platform,
      );

      final bar = tester.getRect(find.byKey(_bar));
      final title = tester.getRect(find.text('Inbox'));
      final subtitle = tester.getRect(find.text(oneLine));
      expect(bar.height, metrics.topBarHeight);
      // 32 title, 2 gap and 20 subtitle centered in 64: 5 above and below.
      expect(title.top - bar.top, 5);
      expect(bar.bottom - subtitle.bottom, 5);
    });

    for (final height in [64.0, 200.0]) {
      testWidgets('centers the bar in a $height tall slot', (tester) async {
        await _pump(
          tester,
          SizedBox(
            height: height,
            child: ZamScreenHeader(
              title: 'Inbox',
              subtitle: oneLine,
              onBack: () {},
            ),
          ),
          platform: platform,
        );

        expect(tester.takeException(), isNull);
        final bar = tester.getRect(find.byKey(_bar));
        final title = tester.getRect(find.text('Inbox'));
        final subtitle = tester.getRect(find.text(oneLine));
        expect(bar.height, height);
        expect(title.top - bar.top, (height - 54) / 2);
        expect(bar.bottom - subtitle.bottom, (height - 54) / 2);
        // The back control keeps at least the minimum tap target.
        final back = tester.getSize(_back());
        expect(back.width, metrics.minTapTarget);
        expect(back.height, greaterThanOrEqualTo(metrics.minTapTarget));
      });
    }

    for (final textScale in [1.0, 2.0]) {
      for (final subtitle in [oneLine, twoLines]) {
        final lines = subtitle == oneLine ? 'one-line' : 'two-line';
        testWidgets('pads a grown bar with a $lines subtitle at '
            '${textScale}x text', (tester) async {
          await _pump(
            tester,
            ZamScreenHeader(
              title: 'Inbox',
              subtitle: subtitle,
              onBack: () {},
              trailing: _trailing(),
            ),
            platform: platform,
            textScale: textScale,
          );

          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byKey(_bar));
          final titleBox = tester.getRect(find.text('Inbox'));
          final subtitleBox = tester.getRect(find.text(subtitle));
          if (bar.height == metrics.topBarHeight) {
            // Only a one-line subtitle at the default size fits the bar.
            expect(subtitle, oneLine);
            expect(textScale, 1.0);
            return;
          }
          if (subtitle == twoLines) {
            expect(subtitleBox.height, greaterThan(40 * textScale - 1));
          }
          expect(titleBox.top - bar.top, moreOrLessEquals(grownPadding));
          expect(
            bar.bottom - subtitleBox.bottom,
            moreOrLessEquals(grownPadding),
          );
          expect(
            tester.getRect(find.byType(ZamScreenHeader)).height,
            bar.height,
          );
        });
      }
    }
  });

  for (final platform in ZamPlatform.values) {
    group('ZamScreenHeader on ${platform.name}', () {
      testWidgets('labels the back control and marks the title a header', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await _pump(
          tester,
          ZamScreenHeader(title: 'Inbox', onBack: () => taps++),
          platform: platform,
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel('Back')),
          isSemantics(label: 'Back', isButton: true, hasTapAction: true),
        );
        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        expect(
          tester.getSemantics(find.text('Inbox')),
          isSemantics(label: 'Inbox', isHeader: true),
        );

        await tester.tap(_back());
        expect(taps, 1);
        handle.dispose();
      });

      for (final textScale in [1.0, 3.2]) {
        testWidgets('sets the subtitle right under the title at '
            '${textScale}x text', (tester) async {
          const title = 'Ρυθμίσεις';
          const subtitle = 'Λογαριασμός και';
          await _pump(
            tester,
            ZamScreenHeader(title: title, subtitle: subtitle, onBack: () {}),
            platform: platform,
            textScale: textScale,
          );

          expect(tester.takeException(), isNull);
          final header = tester.getRect(find.byType(ZamScreenHeader));
          final titleBox = tester.getRect(find.text(title));
          final subtitleBox = tester.getRect(find.text(subtitle));
          // One unit: the same start inset, and a 2 gap.
          expect(subtitleBox.left, titleBox.left);
          expect(subtitleBox.top - titleBox.bottom, 2);
          expect(
            header.contains(subtitleBox.bottomRight - const Offset(1, 1)),
            isTrue,
          );
          final style = _style(tester, subtitle);
          expect(
            style.color,
            testTheme.palette(Brightness.light).mutedForeground,
          );
          expect(style.fontSize, platform == ZamPlatform.ios ? 15 : 14);
          final metrics = ZamPlatformMetrics.of(platform);
          if (platform == ZamPlatform.android) {
            // Title and subtitle share the 64 bar at the default size, and
            // the bar grows with them at large text.
            final bar = tester.getRect(find.byKey(_bar));
            expect(bar.top, lessThanOrEqualTo(titleBox.top));
            expect(bar.bottom, greaterThanOrEqualTo(subtitleBox.bottom));
            if (textScale == 1) {
              expect(header.height, metrics.topBarHeight);
            } else {
              expect(header.height, greaterThan(metrics.topBarHeight));
            }
          } else {
            expect(
              titleBox.top,
              greaterThanOrEqualTo(tester.getRect(find.byKey(_bar)).bottom),
            );
          }
        });
      }

      testWidgets('grows without overflow at 1.3x text', (tester) async {
        await _pump(
          tester,
          ZamScreenHeader(
            title: _long,
            subtitle: '$_long, and its subtitle too',
            onBack: () {},
            trailing: _trailing(),
          ),
          platform: platform,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        final header = tester.getRect(find.byType(ZamScreenHeader));
        final subtitle = _glyphs(tester, '$_long, and its subtitle too');
        expect(
          header.contains(subtitle.bottomRight - const Offset(1, 1)),
          isTrue,
        );
      });
    });
  }

  group('ZamSectionHeader', () {
    testWidgets('uses footnote and the inset group spacing on iOS', (
      tester,
    ) async {
      await _pump(
        tester,
        const ZamSectionHeader(title: 'Account', subtitle: 'Details'),
        platform: ZamPlatform.ios,
      );
      final muted = testTheme.palette(Brightness.light).mutedForeground;

      expect(_style(tester, 'Account').fontSize, 13);
      expect(_style(tester, 'Account').color, muted);
      expect(_style(tester, 'Details').fontSize, 12);
      final header = tester.getRect(find.byType(ZamSectionHeader));
      expect(tester.getRect(find.text('Account')).top - header.top, 16);
      expect(header.bottom - tester.getRect(find.text('Details')).bottom, 6);
    });

    testWidgets('uses label and the list subheader spacing on Android', (
      tester,
    ) async {
      await _pump(
        tester,
        const ZamSectionHeader(title: 'Account'),
        platform: ZamPlatform.android,
      );
      final muted = testTheme.palette(Brightness.light).mutedForeground;

      final style = _style(tester, 'Account');
      expect(style.fontSize, 14);
      expect(style.fontWeight, ZamTypographyTokens.semibold);
      expect(style.color, muted);
      final header = tester.getRect(find.byType(ZamSectionHeader));
      final title = tester.getRect(find.text('Account'));
      expect(title.top - header.top, 16);
      expect(header.bottom - title.bottom, 8);
    });

    for (final platform in ZamPlatform.values) {
      testWidgets('marks the title a header on ${platform.name}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          const ZamSectionHeader(title: 'Account'),
          platform: platform,
        );

        expect(
          tester.getSemantics(find.text('Account')),
          isSemantics(label: 'Account', isHeader: true),
        );
        handle.dispose();
      });

      testWidgets('does not overflow at 1.3x text on ${platform.name}', (
        tester,
      ) async {
        await _pump(
          tester,
          ZamSectionHeader(
            title: _long,
            subtitle: _long,
            trailing: ZamButton(label: 'See all', onPressed: () {}),
          ),
          platform: platform,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
