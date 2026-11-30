import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';
import 'overlay_test_support.dart';

const _action = Key('action');

double _contrast(Color a, Color b) => ZamColorUtils.contrastRatio(a, b);

/// The decorated box that draws the toast surface.
Finder get _surface => find
    .descendant(
      of: find.byType(ZamToastContent),
      matching: find.byType(DecoratedBox),
    )
    .first;

Future<BuildContext> _pump(
  WidgetTester tester,
  ZamPlatform platform, {
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  final host = OverlayHost(tester);
  await host.pump(
    theme: themeFor(platform),
    wrap: (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child,
      ),
    ),
  );
  return host.context;
}

void main() {
  group('ZamToast on iOS', () {
    const platform = ZamPlatform.ios;

    testWidgets('a compact capsule below the status bar', (tester) async {
      final context = await _pump(tester, platform);
      ZamToast.show(context, title: 'Copied');
      await tester.pumpAndSettle();

      final rect = tester.getRect(_surface);
      expect(rect.top, 47 + 16);
      expect(rect.center.dx, 390 / 2);
      expect(rect.width, lessThan(390 - 32));
      final decoration =
          tester.widget<DecoratedBox>(_surface).decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(24));
      // One line makes a capsule: the radius is at least half the height.
      expect(24, greaterThanOrEqualTo(rect.height / 2));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a custom offset keeps clear of the status bar', (
      tester,
    ) async {
      final context = await _pump(tester, platform);
      ZamToast.showCustom(
        context,
        content: const SizedBox(key: _action, width: 100, height: 40),
        offset: const Offset(0, 8),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_action)).top, 47 + 16 + 8);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('slides down into place within 250 ms', (tester) async {
      final context = await _pump(tester, platform);
      ZamToast.show(context, title: 'Copied');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midway = tester.getRect(_surface).top;

      await tester.pump(const Duration(milliseconds: 160));
      final settled = tester.getRect(_surface).top;
      expect(settled, 47 + 16);
      expect(midway, lessThan(settled));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('ZamToast on Android', () {
    const platform = ZamPlatform.android;

    testWidgets('a snack bar above the bottom safe area, across the width', (
      tester,
    ) async {
      final context = await _pump(tester, platform);
      ZamToast.show(context, title: 'Message archived');
      await tester.pumpAndSettle();

      final rect = tester.getRect(_surface);
      expect(rect.bottom, 844 - 34 - 16);
      expect(rect.left, 16);
      expect(rect.right, 390 - 16);
      // material/snack_bar.dart: one line is 48 tall.
      expect(rect.height, 48);
      final decoration =
          tester.widget<DecoratedBox>(_surface).decoration as BoxDecoration;
      expect(decoration.borderRadius, testTheme.radius.toast);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('clears a ZamScaffold bottom bar', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844)
        ..padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      late BuildContext context;
      await tester.pumpApp(
        ZamScaffold(
          body: Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox.expand();
            },
          ),
          // A bar 80 tall above the 34 safe area, as ZamNavigationBar is.
          bottomBar: const Padding(
            padding: EdgeInsets.only(bottom: 34),
            child: SizedBox(height: 80),
          ),
        ),
        theme: themeFor(platform),
      );
      ZamToast.show(context, title: 'Message archived');
      await tester.pumpAndSettle();
      expect(tester.getRect(_surface).bottom, 844 - 34 - 80 - 16);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // A custom toast clears it too.
      ZamToast.showCustom(
        context,
        content: const SizedBox(key: _action, width: 100, height: 40),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_action)).bottom, 844 - 34 - 80 - 16);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a custom offset adds to the bar clearance', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844)
        ..padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      late BuildContext context;
      await tester.pumpApp(
        ZamScaffold(
          body: Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox.expand();
            },
          ),
          bottomBar: const SizedBox(height: 114),
        ),
        theme: themeFor(platform),
      );
      ZamToast.showCustom(
        context,
        content: const SizedBox(key: _action, width: 100, height: 40),
        offset: const Offset(0, 8),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_action)).bottom, 844 - 114 - 16 - 8);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('clears the keyboard, with a custom offset on top', (
      tester,
    ) async {
      final context = await _pump(tester, platform);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      ZamToast.show(context, title: 'Saved');
      await tester.pumpAndSettle();
      expect(tester.getRect(_surface).bottom, 844 - 300 - 16);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      ZamToast.showCustom(
        context,
        content: const SizedBox(key: _action, width: 100, height: 40),
        offset: const Offset(0, 8),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_action)).bottom, 844 - 300 - 16 - 8);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('clears a bar the keyboard lifts, and takes taps where it '
        'is drawn', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844)
        ..padding = const FakeViewPadding(top: 47, bottom: 34)
        ..viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      late BuildContext context;
      var tapped = false;
      await tester.pumpApp(
        ZamScaffold(
          body: Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox.expand();
            },
          ),
          bottomBar: const SizedBox(height: 114),
        ),
        theme: themeFor(platform),
      );
      ZamToast.show(
        context,
        title: 'Saved',
        action: ZamButton(
          key: _action,
          label: 'Undo',
          size: ZamButtonSize.small,
          onPressed: () => tapped = true,
        ),
      );
      await tester.pumpAndSettle();
      // The Android bar sits on the keyboard, and the toast 16 above it,
      // further than half the screen from the bottom.
      expect(tester.getRect(_surface).bottom, 844 - 300 - 114 - 16);
      await tester.tap(find.byKey(_action));
      expect(tapped, isTrue);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('ignores the bar of a route covered by another', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844)
        ..padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.reset);
      late BuildContext context;
      await tester.pumpApp(
        Builder(
          builder: (ctx) {
            context = ctx;
            return const ZamScaffold(
              body: SizedBox.expand(),
              bottomBar: SizedBox(height: 114),
            );
          },
        ),
        theme: themeFor(platform),
      );
      Navigator.of(context).push(
        ZamPageRoute<void>(
          builder: (ctx) {
            context = ctx;
            return const ZamScaffold(body: SizedBox.expand());
          },
        ),
      );
      await tester.pumpAndSettle();
      ZamToast.show(context, title: 'Message archived');
      await tester.pumpAndSettle();
      expect(tester.getRect(_surface).bottom, 844 - 34 - 16);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('slides up into place within 250 ms', (tester) async {
      final context = await _pump(tester, platform);
      ZamToast.show(context, title: 'Message archived');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midway = tester.getRect(_surface).bottom;

      await tester.pump(const Duration(milliseconds: 160));
      final settled = tester.getRect(_surface).bottom;
      expect(settled, 844 - 34 - 16);
      expect(midway, greaterThan(settled));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('uses the inverse surface with the action at the trailing '
        'end', (tester) async {
      final context = await _pump(tester, platform);
      final palette = context.zamPalette;
      ZamToast.show(
        context,
        title: 'Message archived',
        action: const SizedBox(key: _action, width: 64, height: 40),
      );
      await tester.pumpAndSettle();

      final decoration =
          tester.widget<DecoratedBox>(_surface).decoration as BoxDecoration;
      expect(decoration.color, palette.foreground);
      expect(
        tester.widget<Text>(find.text('Message archived')).style!.color,
        palette.background,
      );
      expect(
        tester.getRect(find.byKey(_action)).right,
        tester.getRect(_surface).right - 16,
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    for (final (name, theme, mode) in [
      ('light', testTheme, ZamThemeMode.light),
      ('dark', testTheme, ZamThemeMode.dark),
      ('OLED', testTheme.copyWith(oled: true), ZamThemeMode.dark),
    ]) {
      for (final variant in [
        ZamButtonVariant.ghost,
        ZamButtonVariant.outline,
        ZamButtonVariant.link,
      ]) {
        testWidgets('a ${variant.name} action reaches 4.5:1 on the inverse '
            'surface in $name', (tester) async {
          late BuildContext context;
          await tester.pumpWidget(
            ZamApp(
              theme: theme.copyWith(platform: platform),
              themeMode: mode,
              home: Builder(
                builder: (ctx) {
                  context = ctx;
                  return const SizedBox.expand();
                },
              ),
            ),
          );
          ZamToast.show(
            context,
            title: 'Message archived',
            action: ZamButton(
              label: 'Undo',
              variant: variant,
              size: ZamButtonSize.small,
              onPressed: () {},
            ),
          );
          await tester.pumpAndSettle();

          final surface = tester.widget<DecoratedBox>(_surface).decoration;
          final surfaceColor = (surface as BoxDecoration).color!;
          final label = tester.renderObject<RenderParagraph>(
            find.text('Undo'),
          );
          final color = label.text.style!.color!;
          expect(color.a, 1);
          expect(
            _contrast(color, surfaceColor),
            greaterThanOrEqualTo(4.5),
          );
          await tester.pumpAndSettle(const Duration(seconds: 5));
        });
      }
    }

    for (final (name, theme, brightness) in [
      ('light', testTheme, Brightness.light),
      ('dark', testTheme, Brightness.dark),
      ('OLED', testTheme.copyWith(oled: true), Brightness.dark),
    ]) {
      test('snack bar text and icons keep their contrast in $name', () {
        final android = theme.copyWith(platform: ZamPlatform.android);
        for (final variant in ZamToastVariant.values) {
          final style = android.toastStyle(brightness, variant);
          final subtle = Color.alphaBlend(
            style.subtleForeground,
            style.background,
          );
          expect(
            _contrast(style.foreground, style.background),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrast(subtle, style.background),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrast(style.iconForeground, style.background),
            greaterThanOrEqualTo(3),
          );
        }
      });
    }
  });

  for (final platform in ZamPlatform.values) {
    group('ZamToast on ${platform.name}', () {
      testWidgets('shows for 4 seconds by default', (tester) async {
        final context = await _pump(tester, platform);
        ZamToast.show(context, title: 'Saved');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 3900));
        expect(find.text('Saved'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(find.text('Saved'), findsNothing);
      });

      testWidgets('appears and leaves at once under reduced motion', (
        tester,
      ) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final context = await _pump(tester, platform);
        ZamToast.show(context, title: 'Saved');
        await tester.pump();
        await tester.pump();
        final first = tester.getRect(_surface);
        await tester.pumpAndSettle();
        expect(tester.getRect(_surface), first);

        await ZamToast.hide(context);
        await tester.pump();
        expect(find.text('Saved'), findsNothing);
      });

      testWidgets('does not overflow at 1.3x text with a description and '
          'an action', (tester) async {
        final context = await _pump(
          tester,
          platform,
          textScale: 1.3,
          size: const Size(320, 568),
        );
        ZamToast.show(
          context,
          title: 'Upload failed after three attempts',
          description: const Text(
            'Check your connection and try the upload again.',
          ),
          variant: ZamToastVariant.error,
          action: const SizedBox(key: _action, width: 56, height: 40),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(_surface).right,
          lessThanOrEqualTo(320 - 16),
        );
        await tester.pumpAndSettle(const Duration(seconds: 5));
      });
    });
  }
}
