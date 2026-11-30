import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

/// The style the framework hands the platform for the status bar area, as
/// RenderView reads it from the layer tree at the top of the screen.
Future<SystemUiOverlayStyle?> _appliedStyle(WidgetTester tester) async {
  await tester.pump();
  // RenderView posts the style in a microtask after the frame.
  await tester.idle();
  return SystemChrome.latestStyle;
}

void main() {
  // A style no test expects, so a frame that applies nothing fails.
  setUp(() => SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark));

  for (final (name, mode, theme, brightness, icons) in [
    ('light', ZamThemeMode.light, testTheme, Brightness.light, Brightness.dark),
    ('dark', ZamThemeMode.dark, testTheme, Brightness.dark, Brightness.light),
    (
      'OLED',
      ZamThemeMode.dark,
      testTheme.copyWith(oled: true),
      Brightness.dark,
      Brightness.light,
    ),
  ]) {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('ZamApp sets a transparent status bar, a page-colored '
          'navigation bar and ${icons.name} icons on a $name theme on '
          '${platform.name}', (tester) async {
        await tester.pumpWidget(
          ZamApp(theme: theme, themeMode: mode, home: const SizedBox.expand()),
        );
        final style = await _appliedStyle(tester);

        expect(style, isNotNull);
        expect(style!.statusBarIconBrightness, icons);
        expect(style.statusBarColor, const Color(0x00000000));
        // iOS reads the brightness behind the bar: light behind means dark
        // status bar text.
        expect(
          style.statusBarBrightness,
          icons == Brightness.dark ? Brightness.light : Brightness.dark,
        );
        // Only Android has a navigation bar the app styles. Below Android 15
        // it is opaque in the page background, so the window background
        // from styles.xml never shows behind the icons.
        if (platform == TargetPlatform.android) {
          final background = theme.palette(brightness).background;
          expect(background.a, 1);
          expect(style.systemNavigationBarIconBrightness, icons);
          expect(style.systemNavigationBarColor, background);
          expect(style.systemNavigationBarDividerColor, background);
          expect(style.systemNavigationBarContrastEnforced, isNull);
        }
      }, variant: TargetPlatformVariant.only(platform));
    }
  }

  testWidgets('a screen overrides the app style with its own region', (
    tester,
  ) async {
    await tester.pumpWidget(
      ZamApp(
        theme: testTheme,
        themeMode: ZamThemeMode.light,
        home: const AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: SizedBox.expand(),
        ),
      ),
    );
    final style = await _appliedStyle(tester);

    expect(style, SystemUiOverlayStyle.light);
  });

  testWidgets('the style follows a brightness change', (tester) async {
    Widget app(ZamThemeMode mode) => ZamApp(
      theme: testTheme,
      themeMode: mode,
      home: const SizedBox.expand(),
    );
    await tester.pumpWidget(app(ZamThemeMode.light));
    expect(
      (await _appliedStyle(tester))!.statusBarIconBrightness,
      Brightness.dark,
    );

    await tester.pumpWidget(app(ZamThemeMode.dark));
    await tester.pumpAndSettle();
    expect(
      (await _appliedStyle(tester))!.statusBarIconBrightness,
      Brightness.light,
    );
  });
}
