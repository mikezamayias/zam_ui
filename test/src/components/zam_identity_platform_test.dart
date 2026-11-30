import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

const _icon = IconData(0xe88e, fontFamily: 'TestIcons');

Future<void> _pump(
  WidgetTester tester,
  ZamPlatform platform,
  Widget child, {
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 640);
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child,
      ),
    ),
    theme: testTheme.copyWith(platform: platform),
  );
}

double? _size(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.fontSize;

void main() {
  // ZamEmptyState, ZamStatTile and ZamSurface keep zam_ui's look on both
  // platforms. Only the type roles follow the platform scale.
  for (final (platform, title, headline, subhead) in [
    (ZamPlatform.ios, 22.0, 17.0, 15.0),
    (ZamPlatform.android, 24.0, 16.0, 14.0),
  ]) {
    group('identity components on ${platform.name}', () {
      testWidgets('ZamEmptyState sets its text in the platform scale', (
        tester,
      ) async {
        await _pump(
          tester,
          platform,
          const ZamEmptyState(icon: _icon, title: 'Empty', message: 'None'),
        );

        expect(_size(tester, 'Empty'), title);
        expect(_size(tester, 'None'), subhead);
      });

      testWidgets('ZamStatTile sets its value in the platform headline', (
        tester,
      ) async {
        await _pump(
          tester,
          platform,
          const Center(
            child: ZamStatTile(label: 'Days', value: '42'),
          ),
        );

        expect(_size(tester, '42'), headline);
      });

      testWidgets('ZamSurface keeps its radius and padding', (tester) async {
        await _pump(
          tester,
          platform,
          const Center(child: ZamSurface(child: Text('Card'))),
        );

        final box = tester.widget<Container>(
          find.descendant(
            of: find.byType(ZamSurface),
            matching: find.byType(Container),
          ),
        );
        expect(
          (box.decoration! as BoxDecoration).borderRadius,
          testTheme.radius.xl,
        );
        expect(box.padding, testTheme.insets.card);
      });

      testWidgets('none of them overflow at 1.3x text', (tester) async {
        const long = 'A long line of text that has to wrap at a larger size';
        await _pump(
          tester,
          platform,
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(
                  height: 400,
                  child: ZamEmptyState(icon: _icon, title: long, message: long),
                ),
                const ZamStatTile(label: long, value: '1,234,567'),
                ZamSurface(
                  semanticLabel: 'Card',
                  onTap: () {},
                  child: const Text(long),
                ),
              ],
            ),
          ),
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
      });
    });
  }
}
