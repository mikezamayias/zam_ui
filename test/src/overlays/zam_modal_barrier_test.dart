import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

/// The platform scrims: cupertino/route.dart kCupertinoModalBarrierColor in
/// light and dark, and the M3 scrim, black at 0.32.
const Map<(ZamPlatform, Brightness), Color> _expected = {
  (ZamPlatform.ios, Brightness.light): Color(0x33000000),
  (ZamPlatform.ios, Brightness.dark): Color(0x7A000000),
  (ZamPlatform.android, Brightness.light): Color(0x52000000),
  (ZamPlatform.android, Brightness.dark): Color(0x52000000),
};

void main() {
  test('the metrics hold the platform scrims', () {
    for (final MapEntry(key: (platform, brightness), value: color)
        in _expected.entries) {
      expect(
        ZamPlatformMetrics.of(platform).modalBarrierColor(brightness),
        color,
      );
    }
    expect(_expected[(ZamPlatform.android, Brightness.light)]!.a, 82 / 255);
  });

  for (final MapEntry(key: (platform, brightness), value: color)
      in _expected.entries) {
    final name = '${platform.name} in ${brightness.name}';

    Future<BuildContext> pump(WidgetTester tester) async {
      final theme = testTheme.copyWith(platform: platform);
      late BuildContext context;
      await tester.pumpWidget(
        ZamApp(
          theme: theme,
          darkTheme: theme,
          themeMode: brightness == Brightness.light
              ? ZamThemeMode.light
              : ZamThemeMode.dark,
          home: Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      return context;
    }

    Color barrier(WidgetTester tester) =>
        tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color!;

    testWidgets('a dialog dims with the platform scrim on $name', (
      tester,
    ) async {
      final context = await pump(tester);
      showZamDialog<void>(
        context: context,
        builder: (_) => const SizedBox(width: 10, height: 10),
      ).ignore();
      await tester.pumpAndSettle();
      expect(barrier(tester), color);
    });

    testWidgets('a sheet dims with the platform scrim on $name', (
      tester,
    ) async {
      final context = await pump(tester);
      showZamSheet<void>(
        context: context,
        builder: (_) => const SizedBox(height: 100),
      ).ignore();
      await tester.pumpAndSettle();
      expect(barrier(tester), color);
    });
  }

  testWidgets('an app color replaces the scrim', (tester) async {
    late BuildContext context;
    await tester.pumpApp(
      Builder(
        builder: (ctx) {
          context = ctx;
          return const SizedBox.expand();
        },
      ),
    );
    showZamDialog<void>(
      context: context,
      barrierColor: const Color(0x11000000),
      builder: (_) => const SizedBox(width: 10, height: 10),
    ).ignore();
    await tester.pumpAndSettle();
    expect(
      tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
      const Color(0x11000000),
    );
  });
}
