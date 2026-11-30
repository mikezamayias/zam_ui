import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/pump_app.dart';

const _screen = Size(390, 844);
const _surface = ValueKey<String>('zam-navigation-surface');
const _highlight = ValueKey<String>('zam-navigation-highlight');
const _indicator = ValueKey<String>('zam-navigation-indicator');

const _destinations = [
  ZamNavigationDestination(
    icon: Icon(IconData(0xe88a, fontFamily: 'TestIcons')),
    label: 'Home',
  ),
  ZamNavigationDestination(
    icon: Icon(IconData(0xe8b6, fontFamily: 'TestIcons')),
    label: 'Search',
  ),
  ZamNavigationDestination(
    icon: Icon(IconData(0xe7fd, fontFamily: 'TestIcons')),
    selectedIcon: Icon(IconData(0xe7fe, fontFamily: 'TestIcons')),
    label: 'Profile',
  ),
];

Future<void> _pumpBar(
  WidgetTester tester, {
  required ZamPlatform platform,
  int selectedIndex = 0,
  ValueChanged<int>? onSelected,
  List<ZamNavigationDestination> destinations = _destinations,
  double textScale = 1,
  bool disableAnimations = false,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var selected = selectedIndex;
  await tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
          padding: padding,
        ),
        // Holds the selection, as an app would, so a tap moves it.
        child: StatefulBuilder(
          builder: (context, setState) => ZamScaffold(
            body: const SizedBox.expand(),
            bottomBar: ZamNavigationBar(
              destinations: destinations,
              selectedIndex: selected,
              onSelected: (index) {
                onSelected?.call(index);
                setState(() => selected = index);
              },
            ),
          ),
        ),
      ),
    ),
    theme: testTheme.copyWith(platform: platform),
  );
}

Rect _item(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(ZamPressable)),
);

RenderParagraph _paragraph(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label));

void main() {
  group('ZamNavigationBar on iOS', () {
    const platform = ZamPlatform.ios;
    const metrics = ZamPlatformMetrics.ios;

    testWidgets('floats as a capsule inset from the screen edges', (
      tester,
    ) async {
      await _pumpBar(tester, platform: platform);

      final surface = tester.getRect(find.byKey(_surface));
      expect(surface.left, 16);
      expect(surface.right, _screen.width - 16);
      expect(surface.bottom, _screen.height - 16);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byKey(_indicator), findsNothing);
    });

    testWidgets('sits above the home indicator in its bottom gap', (
      tester,
    ) async {
      await _pumpBar(
        tester,
        platform: platform,
        padding: const EdgeInsets.only(bottom: 34, left: 0),
      );

      final surface = tester.getRect(find.byKey(_surface));
      expect(surface.bottom, _screen.height - 16);
    });

    testWidgets('uses the iOS tab bar height and icon size', (tester) async {
      await _pumpBar(tester, platform: platform);

      expect(_item(tester, 'Home').height, metrics.navigationBarHeight);
      expect(
        tester.getSize(find.byType(Icon).first),
        Size.square(metrics.navigationBarIconSize),
      );
    });

    testWidgets('slides the highlight behind the active tab', (tester) async {
      var selected = 0;
      await _pumpBar(
        tester,
        platform: platform,
        onSelected: (index) => selected = index,
      );
      expect(
        tester.getRect(find.byKey(_highlight)).center.dx,
        closeTo(_item(tester, 'Home').center.dx, 0.5),
      );

      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midway = tester.getRect(find.byKey(_highlight)).center.dx;
      expect(midway, lessThan(_item(tester, 'Profile').center.dx - 1));

      // The motion ends inside 300 ms.
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.getRect(find.byKey(_highlight)).center.dx,
        closeTo(_item(tester, 'Profile').center.dx, 0.5),
      );
      expect(selected, 2);
    });

    testWidgets('moves the highlight at once with Reduce Motion', (
      tester,
    ) async {
      await _pumpBar(tester, platform: platform, disableAnimations: true);
      await tester.tap(find.text('Search'));
      await tester.pump();

      expect(
        tester.getRect(find.byKey(_highlight)).center.dx,
        closeTo(_item(tester, 'Search').center.dx, 0.5),
      );
    });
  });

  group('ZamNavigationBar on Android', () {
    const platform = ZamPlatform.android;
    const metrics = ZamPlatformMetrics.android;

    testWidgets('spans the screen at the Material 3 height', (tester) async {
      await _pumpBar(tester, platform: platform);

      final surface = tester.getRect(find.byKey(_surface));
      expect(surface.left, 0);
      expect(surface.width, _screen.width);
      expect(surface.bottom, _screen.height);
      expect(surface.height, metrics.navigationBarHeight);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byKey(_highlight), findsNothing);
    });

    testWidgets('runs its surface under the system navigation', (
      tester,
    ) async {
      await _pumpBar(
        tester,
        platform: platform,
        padding: const EdgeInsets.only(bottom: 24),
      );

      final surface = tester.getRect(find.byKey(_surface));
      expect(surface.height, metrics.navigationBarHeight + 24);
      expect(_item(tester, 'Home').bottom, _screen.height - 24);
    });

    testWidgets('draws the 64 x 32 pill behind the active icon', (
      tester,
    ) async {
      await _pumpBar(tester, platform: platform, selectedIndex: 1);
      await tester.pumpAndSettle();

      final indicators = find.byKey(_indicator);
      expect(indicators, findsNWidgets(3));
      final searchIndicator = find.descendant(
        of: find.ancestor(
          of: find.text('Search'),
          matching: find.byType(ZamPressable),
        ),
        matching: indicators,
      );
      expect(tester.getSize(searchIndicator), const Size(64, 32));
      final searchIcon = find.descendant(
        of: find.ancestor(
          of: find.text('Search'),
          matching: find.byType(ZamPressable),
        ),
        matching: find.byType(Icon),
      );
      expect(
        tester.getCenter(searchIcon),
        tester.getCenter(searchIndicator),
      );
      expect(
        tester.getSize(searchIcon),
        Size.square(metrics.navigationBarIconSize),
      );
      // The inactive pills are invisible.
      final opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: indicators, matching: find.byType(Opacity)),
          )
          .map((opacity) => opacity.opacity)
          .toList();
      expect(opacities, [0, 1, 0]);
    });

    testWidgets('grows the pill within 300 ms', (
      tester,
    ) async {
      await _pumpBar(tester, platform: platform);
      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      double profileOpacity() => tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.byKey(_indicator),
              matching: find.byType(Opacity),
            ),
          )
          .last
          .opacity;
      expect(profileOpacity(), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(profileOpacity(), 1);
    });

    testWidgets('shows the pill at once with Reduce Motion', (tester) async {
      await _pumpBar(tester, platform: platform, disableAnimations: true);
      await tester.tap(find.text('Search'));
      await tester.pump();
      double searchOpacity() => tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.byKey(_indicator),
              matching: find.byType(Opacity),
            ),
          )
          .elementAt(1)
          .opacity;
      expect(searchOpacity(), 1);
    });
  });

  for (final platform in ZamPlatform.values) {
    group('ZamNavigationBar on ${platform.name}', () {
      testWidgets('marks the active tab in accent and SemiBold', (
        tester,
      ) async {
        await _pumpBar(tester, platform: platform, selectedIndex: 2);
        final palette = testTheme.palette(Brightness.light);

        final active = _paragraph(tester, 'Profile').text.style!;
        final inactive = _paragraph(tester, 'Home').text.style!;
        expect(active.color, palette.primaryText);
        expect(active.fontWeight, ZamTypographyTokens.semibold);
        expect(inactive.color, palette.mutedForeground);
        expect(inactive.fontWeight, ZamTypographyTokens.regular);
        expect(
          find.byIcon(const IconData(0xe7fe, fontFamily: 'TestIcons')),
          findsOneWidget,
        );
        expect(
          find.byIcon(const IconData(0xe7fd, fontFamily: 'TestIcons')),
          findsNothing,
        );
      });

      testWidgets('calls onSelected with the tapped index', (tester) async {
        final taps = <int>[];
        await _pumpBar(tester, platform: platform, onSelected: taps.add);

        await tester.tap(find.text('Search'));
        await tester.tap(find.text('Home'));
        expect(taps, [1, 0]);
      });

      testWidgets('gives every tab the minimum tap target', (tester) async {
        await _pumpBar(tester, platform: platform);
        final metrics = ZamPlatformMetrics.of(platform);

        for (final label in ['Home', 'Search', 'Profile']) {
          final item = _item(tester, label);
          expect(item.width, greaterThanOrEqualTo(metrics.minTapTarget));
          expect(item.height, greaterThanOrEqualTo(metrics.minTapTarget));
        }
      });

      testWidgets('exposes each tab as a selectable button', (tester) async {
        final handle = tester.ensureSemantics();
        final taps = <int>[];
        await _pumpBar(tester, platform: platform, onSelected: taps.add);

        expect(
          tester.getSemantics(find.bySemanticsLabel('Home')),
          isSemantics(
            label: 'Home',
            isButton: true,
            hasSelectedState: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Search')),
          isSemantics(
            label: 'Search',
            isButton: true,
            hasSelectedState: true,
            isSelected: false,
            hasTapAction: true,
          ),
        );
        // The label is read once, from the tab, not again from the text.
        expect(find.bySemanticsLabel('Search'), findsOneWidget);
        tester.semantics.tap(find.semantics.byLabel('Search'));
        expect(taps, [1]);
        handle.dispose();
      });

      testWidgets('shrinks a long label to the default size, then '
          'ellipsizes it', (tester) async {
        await _pumpBar(
          tester,
          platform: platform,
          textScale: 2,
          destinations: const [
            ZamNavigationDestination(
              icon: Icon(IconData(0xe88a, fontFamily: 'TestIcons')),
              label: 'A considerably long destination label',
            ),
            ZamNavigationDestination(
              icon: Icon(IconData(0xe8b6, fontFamily: 'TestIcons')),
              label: 'Search',
            ),
          ],
        );

        expect(tester.takeException(), isNull);
        final long = _paragraph(
          tester,
          'A considerably long destination label',
        );
        // It does not fit even at the default size, the floor.
        expect(long.textScaler.scale(10), closeTo(10, 0.001));
        expect(_paragraph(tester, 'Search').textScaler.scale(10), 13);
        expect(long.maxLines, 1);
        expect(long.overflow, TextOverflow.ellipsis);
        expect(long.didExceedMaxLines, isTrue);
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pumpBar(tester, platform: platform, textScale: 1.3);

        expect(tester.takeException(), isNull);
        final metrics = ZamPlatformMetrics.of(platform);
        expect(
          _item(tester, 'Home').height,
          greaterThanOrEqualTo(metrics.navigationBarHeight),
        );
      });
    });
  }
}
