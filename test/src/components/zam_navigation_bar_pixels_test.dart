import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

/// The test blue, a violet, Healpen's pastel teal and a pale pink.
const _seeds = [
  Color(0xFF2F55BF),
  Color(0xFF7C3AED),
  Color(0xFF80CBC4),
  Color(0xFFFFD1DC),
];

const List<(String, Brightness, bool)> _modes = [
  ('light', Brightness.light, false),
  ('dark', Brightness.dark, false),
  ('OLED', Brightness.dark, true),
];

const _frame = ValueKey<String>('frame');
const _highlight = ValueKey<String>('zam-navigation-highlight');
const _label = 'Home';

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

void main() {
  setUpAll(loadOpenRunde);

  // The contrast of the active iOS label on the pixels drawn behind it, not
  // on the colors the bar is modelled from, so anything else painted under
  // the translucent capsule, such as its own shadow, counts.
  for (final seed in _seeds) {
    for (final (name, brightness, oled) in _modes) {
      final hex = seed.toARGB32().toRadixString(16);
      testWidgets('the active iOS label reaches 4.5:1 on the rendered '
          'highlight for $hex in $name', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        final theme = ZamThemeData(
          colors: ZamColorTokens.fromSeed(primary: seed),
          icons: testTheme.icons,
          platform: ZamPlatform.ios,
          oled: oled,
        );
        await tester.pumpWidget(
          ZamApp(
            theme: theme,
            darkTheme: theme,
            themeMode: brightness == Brightness.light
                ? ZamThemeMode.light
                : ZamThemeMode.dark,
            home: RepaintBoundary(
              key: _frame,
              child: ZamScaffold(
                body: const SizedBox.expand(),
                bottomBar: ZamNavigationBar(
                  selectedIndex: 0,
                  onSelected: (_) {},
                  destinations: const [
                    ZamNavigationDestination(
                      icon: Icon(IconData(0xe88a)),
                      label: _label,
                    ),
                    ZamNavigationDestination(
                      icon: Icon(IconData(0xe8b6)),
                      label: 'Search',
                    ),
                    ZamNavigationDestination(
                      icon: Icon(IconData(0xe7fd)),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(_frame),
        );
        final bytes = (await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            return await image.toByteData();
          } finally {
            image.dispose();
          }
        }))!;
        final width = boundary.size.width.round();
        Color pixel(int x, int y) {
          final i = (y * width + x) * 4;
          return Color.fromARGB(
            bytes.getUint8(i + 3),
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          );
        }

        final label = tester
            .renderObject<RenderParagraph>(find.text(_label))
            .text
            .style!
            .color!;
        final highlight = tester.getRect(find.byKey(_highlight));
        final glyphs = _glyphs(tester, _label).inflate(2);
        // The highlight on the label's lines, clear of the glyphs and of the
        // highlight's rounded ends.
        final inset = highlight.height / 2;
        var samples = 0;
        var worst = double.infinity;
        for (var y = glyphs.top.ceil(); y < glyphs.bottom.floor(); y++) {
          for (
            var x = (highlight.left + inset).ceil();
            x < (highlight.right - inset).floor();
            x++
          ) {
            if (x >= glyphs.left && x <= glyphs.right) continue;
            final ratio = ZamColorUtils.contrastRatio(label, pixel(x, y));
            if (ratio < worst) worst = ratio;
            samples++;
          }
        }
        expect(samples, greaterThan(100));
        expect(worst, greaterThanOrEqualTo(4.5));
      });
    }
  }

  // The test renderer draws a shadow's blur as a hard edge, so the shadow's
  // pixels outside the capsule cannot be read. The paint calls show it is
  // drawn, outside the capsule only.
  testWidgets('the iOS bar still draws its shadow, clipped to outside the '
      'capsule', (tester) async {
    final theme = testTheme.copyWith(platform: ZamPlatform.ios);
    await tester.pumpApp(
      ZamScaffold(
        body: const SizedBox.expand(),
        bottomBar: ZamNavigationBar(
          selectedIndex: 0,
          onSelected: (_) {},
          destinations: const [
            ZamNavigationDestination(icon: Icon(IconData(0xe88a)), label: 'A'),
            ZamNavigationDestination(icon: Icon(IconData(0xe8b6)), label: 'B'),
          ],
        ),
      ),
      theme: theme,
    );

    final shadow = theme.shadows.nav(Brightness.light).single;
    final bar = tester.renderObject(find.byType(ZamNavigationBar));
    expect(
      bar,
      paints
        ..save()
        ..clipPath()
        ..rrect(color: shadow.color)
        ..restore(),
    );
  });

  testWidgets('a tap beside the iOS capsule corner reaches the content '
      'under it', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      ZamScaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: const SizedBox.expand(),
        ),
        bottomBar: ZamNavigationBar(
          selectedIndex: 0,
          onSelected: (_) {},
          destinations: const [
            ZamNavigationDestination(icon: Icon(IconData(0xe88a)), label: 'A'),
            ZamNavigationDestination(icon: Icon(IconData(0xe8b6)), label: 'B'),
          ],
        ),
      ),
      theme: testTheme.copyWith(platform: ZamPlatform.ios),
    );

    final capsule = tester.getRect(
      find.byKey(const ValueKey<String>('zam-navigation-surface')),
    );
    // Inside the capsule's bounding box, outside its rounded shape.
    await tester.tapAt(capsule.topLeft + const Offset(2, 2));
    expect(taps, 1);
  });
}
