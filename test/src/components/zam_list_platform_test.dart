import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

const _icon = IconData(0xe88e, fontFamily: 'TestIcons');
const _row = Key('row');

ZamThemeData _theme(ZamPlatform platform) =>
    testTheme.copyWith(platform: platform);

Future<void> _pump(
  WidgetTester tester,
  ZamPlatform platform,
  Widget child, {
  double textScale = 1,
  double width = 360,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: SingleChildScrollView(child: child),
        ),
      ),
    ),
    theme: _theme(platform),
  );
}

Finder get _chevron => find.byIcon(testTheme.icons.chevronRight);

/// The left edge of each separator line in a group.
List<double> _separatorStarts(WidgetTester tester) => [
  for (final element
      in find
          .descendant(
            of: find.byType(ZamDivider),
            matching: find.byType(ColoredBox),
          )
          .evaluate())
    tester.getRect(find.byWidget(element.widget)).left,
];

void main() {
  group('ZamListTile on iOS', () {
    const platform = ZamPlatform.ios;

    testWidgets('is 44 tall, or 48 or more with a subtitle', (tester) async {
      await _pump(
        tester,
        platform,
        const Column(
          children: [
            ZamListTile(key: _row, title: 'One line'),
            ZamListTile(key: Key('two'), title: 'Two', subtitle: 'Lines'),
          ],
        ),
      );

      expect(tester.getSize(find.byKey(_row)).height, 44);
      expect(
        tester.getSize(find.byKey(const Key('two'))).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('pads 14 at both sides and starts the text at 56 past a '
        'leading icon of 20', (tester) async {
      await _pump(
        tester,
        platform,
        const ZamListTile(title: 'Title', leading: Icon(_icon)),
      );

      expect(tester.getRect(find.text('Title')).left, 14 + 30 + 12);
      expect(tester.getSize(find.byIcon(_icon)), const Size(20, 20));
      expect(tester.getCenter(find.byIcon(_icon)).dx, 14 + 15);
    });

    testWidgets('shows a chevron on a row that opens something', (
      tester,
    ) async {
      await _pump(
        tester,
        platform,
        ZamListTile(title: 'Open', semanticLabel: 'Open', onTap: () {}),
      );

      expect(_chevron, findsOneWidget);
      expect(tester.getRect(_chevron).right, 360 - 14);
    });

    testWidgets('shows a trailing value in place of the chevron', (
      tester,
    ) async {
      await _pump(
        tester,
        platform,
        ZamListTile(
          title: 'Language',
          trailing: const Text('English'),
          semanticLabel: 'Language',
          onTap: () {},
        ),
      );

      expect(_chevron, findsNothing);
      final context = tester.element(find.text('English'));
      final style = DefaultTextStyle.of(context).style;
      expect(style.color, context.zamPalette.mutedForeground);
      expect(style.fontSize, context.zam.typography.body(context).fontSize);
    });

    testWidgets('insets its own divider to the text', (tester) async {
      await _pump(
        tester,
        platform,
        const ZamListTile(
          title: 'Title',
          leading: Icon(_icon),
          showDivider: true,
        ),
      );

      expect(_separatorStarts(tester), [14 + 30 + 12]);
    });
  });

  group('ZamListTile on Android', () {
    const platform = ZamPlatform.android;

    testWidgets('is 56 tall, or 72 with a subtitle', (tester) async {
      await _pump(
        tester,
        platform,
        const Column(
          children: [
            ZamListTile(key: _row, title: 'One line'),
            ZamListTile(key: Key('two'), title: 'Two', subtitle: 'Lines'),
          ],
        ),
      );

      expect(tester.getSize(find.byKey(_row)).height, 56);
      expect(tester.getSize(find.byKey(const Key('two'))).height, 72);
    });

    testWidgets('pads 16 and 24 and puts the text 16 past a leading icon '
        'of 24', (tester) async {
      await _pump(
        tester,
        platform,
        const ZamListTile(
          title: 'Title',
          leading: Icon(_icon),
          trailing: SizedBox(key: Key('end'), width: 10, height: 10),
        ),
      );

      expect(tester.getRect(find.text('Title')).left, 16 + 24 + 16);
      expect(tester.getSize(find.byIcon(_icon)), const Size(24, 24));
      expect(tester.getRect(find.byKey(const Key('end'))).right, 360 - 24);
    });

    testWidgets('shows no chevron, as M3 lists use none', (tester) async {
      await _pump(
        tester,
        platform,
        ZamListTile(title: 'Open', semanticLabel: 'Open', onTap: () {}),
      );

      expect(_chevron, findsNothing);
    });

    testWidgets('draws its own divider full width', (tester) async {
      await _pump(
        tester,
        platform,
        const ZamListTile(
          title: 'Title',
          leading: Icon(_icon),
          showDivider: true,
        ),
      );

      expect(_separatorStarts(tester), [0]);
    });

    testWidgets('a dense row is the 48 tap target tall', (tester) async {
      await _pump(
        tester,
        platform,
        const ZamListTile(key: _row, title: 'Dense', dense: true),
      );

      expect(tester.getSize(find.byKey(_row)).height, 48);
    });
  });

  for (final platform in ZamPlatform.values) {
    group('ZamListTile on ${platform.name}', () {
      testWidgets('is a labeled button that meets the tap target guideline', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        var taps = 0;
        await _pump(
          tester,
          platform,
          ZamListTile(
            title: 'Privacy',
            semanticLabel: 'Privacy settings',
            onTap: () => taps++,
          ),
        );

        final node = find.semantics.byPredicate(
          (node) =>
              node.label == 'Privacy settings' && node.flagsCollection.isButton,
        );
        expect(node, findsOneWidget);
        tester.semantics.tap(node);
        expect(taps, 1);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        semantics.dispose();
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pump(
          tester,
          platform,
          ZamListGroup(
            children: [
              ZamListTile(
                title: 'A long row title that has to wrap at large text',
                subtitle: 'And a subtitle that wraps below it as well',
                leading: const Icon(_icon),
                trailing: const Text('Value'),
                semanticLabel: 'Row',
                onTap: () {},
              ),
              const ZamListTile(title: 'Second row'),
            ],
          ),
          textScale: 1.3,
          width: 320,
        );

        expect(tester.takeException(), isNull);
      });
    });
  }

  group('ZamListGroup', () {
    Widget group() => ZamListGroup(
      children: [
        const ZamListTile(title: 'Plain'),
        const ZamListTile(title: 'With icon', leading: Icon(_icon)),
        ZamListTile(title: 'Last', semanticLabel: 'Last', onTap: () {}),
      ],
    );

    testWidgets('draws one surface around the rows on both platforms', (
      tester,
    ) async {
      for (final platform in ZamPlatform.values) {
        await _pump(tester, platform, group());
        final surface = tester.widget<ZamSurface>(find.byType(ZamSurface));
        expect(surface.radius, testTheme.radius.xl);
        expect(surface.padding, EdgeInsets.zero);
        expect(find.byType(ZamListTile), findsNWidgets(3));
      }
    });

    testWidgets('insets iOS separators to the text of the row above', (
      tester,
    ) async {
      await _pump(tester, ZamPlatform.ios, group());

      // The surface border is one hairline in from the left edge.
      expect(_separatorStarts(tester), [1 + 14, 1 + 14 + 42]);
    });

    testWidgets('runs Android separators the full width', (tester) async {
      await _pump(tester, ZamPlatform.android, group());

      expect(_separatorStarts(tester), [1, 1]);
    });

    testWidgets('mirrors iOS separators in right-to-left', (tester) async {
      await _pump(
        tester,
        ZamPlatform.ios,
        Directionality(textDirection: TextDirection.rtl, child: group()),
      );

      final lines = find
          .descendant(
            of: find.byType(ZamDivider),
            matching: find.byType(ColoredBox),
          )
          .evaluate()
          .map((e) => tester.getRect(find.byWidget(e.widget)).right)
          .toList();
      expect(lines, [360 - 1 - 14, 360 - 1 - 14 - 42]);
    });

    testWidgets('clips rows to its corners', (tester) async {
      await _pump(tester, ZamPlatform.android, group());

      final clip = tester.widget<ClipRRect>(
        find.descendant(
          of: find.byType(ZamListGroup),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(16 - 1));
    });
  });

  group('separators', () {
    for (final (platform, dpr, thickness) in [
      (ZamPlatform.ios, 3.0, 1 / 3),
      (ZamPlatform.ios, 2.0, 1 / 2),
      (ZamPlatform.android, 3.0, 1.0),
    ]) {
      testWidgets('are $thickness thick on ${platform.name} at ${dpr}x', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = dpr
          ..physicalSize = Size(360 * dpr, 800 * dpr);
        addTearDown(tester.view.reset);
        await tester.pumpApp(
          const Align(
            alignment: Alignment.topLeft,
            child: ZamListGroup(
              children: [
                ZamListTile(title: 'One'),
                ZamListTile(title: 'Two'),
              ],
            ),
          ),
          theme: _theme(platform),
        );

        final line = find.descendant(
          of: find.byType(ZamDivider),
          matching: find.byType(ColoredBox),
        );
        expect(tester.getSize(line).height, closeTo(thickness, 1e-9));
      });
    }
  });
}
