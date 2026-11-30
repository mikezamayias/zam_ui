import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/pump_app.dart';

/// A parent that owns the value, as an app would.
class _Host extends StatefulWidget {
  const _Host({super.key, this.changes, this.enabled = true, this.focusNode});

  final List<bool>? changes;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  bool _value = false;

  @override
  Widget build(BuildContext context) => Center(
    child: ZamSwitch(
      value: _value,
      semanticLabel: 'Reminders',
      focusNode: widget.focusNode,
      onChanged: widget.enabled
          ? (value) {
              widget.changes?.add(value);
              setState(() => _value = value);
            }
          : null,
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required ZamPlatform platform,
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  await tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: child,
      ),
    ),
    theme: testTheme.copyWith(platform: platform),
  );
  // The app's own entrance settles first, so only the switch animates.
  await tester.pumpAndSettle();
}

Finder get _track => find.descendant(
  of: find.byType(ZamSwitch),
  matching: find.byType(CustomPaint),
);

/// The track and its edge, then on iOS the thumb shadows, which the thumb
/// paints over.
PaintPattern _upToThumb(ZamPlatform platform, {Color? track}) {
  final pattern = paints
    ..rrect(color: track)
    ..rrect(color: track);
  if (platform == ZamPlatform.ios) {
    for (final _ in testTheme.shadows.switchThumb) {
      pattern.rrect();
    }
  }
  return pattern;
}

void main() {
  const tracks = {
    ZamPlatform.ios: Size(51, 31),
    ZamPlatform.android: Size(52, 32),
  };
  // The thumb at the on end: its centre half the track height in from the
  // trailing end, at the on size (27 on iOS, 24 on Android).
  final onThumbs = {
    ZamPlatform.ios: RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(51 - 15.5, 15.5),
        width: 27,
        height: 27,
      ),
      const Radius.circular(13.5),
    ),
    ZamPlatform.android: RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(52 - 16, 16), width: 24, height: 24),
      const Radius.circular(12),
    ),
  };

  for (final platform in ZamPlatform.values) {
    final metrics = ZamPlatformMetrics.of(platform);

    group('ZamSwitch on ${platform.name}', () {
      testWidgets('draws the platform track inside the minimum tap target', (
        tester,
      ) async {
        await _pump(tester, const _Host(), platform: platform);

        expect(tester.getSize(_track.first), tracks[platform]);
        final target = tester.getSize(find.byType(ZamSwitch));
        expect(target.height, metrics.minTapTarget);
        expect(target.width, tracks[platform]!.width);
      });

      testWidgets('a tap toggles it on and off', (tester) async {
        final changes = <bool>[];
        await _pump(tester, _Host(changes: changes), platform: platform);

        await tester.tap(find.byType(ZamSwitch));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ZamSwitch));
        await tester.pumpAndSettle();

        expect(changes, [true, false]);
      });

      testWidgets('a tap in the margin of the hit area toggles it', (
        tester,
      ) async {
        final changes = <bool>[];
        await _pump(tester, _Host(changes: changes), platform: platform);

        final target = tester.getRect(find.byType(ZamSwitch));
        await tester.tapAt(target.topCenter + const Offset(0, 2));
        expect(changes, [true]);
      });

      testWidgets('a drag past the middle toggles it', (tester) async {
        final changes = <bool>[];
        await _pump(tester, _Host(changes: changes), platform: platform);

        await tester.drag(find.byType(ZamSwitch), const Offset(40, 0));
        await tester.pumpAndSettle();
        expect(changes, [true]);

        // A drag back that ends before the middle stays on. The first 18
        // pixels are the touch slop, which does not move the thumb.
        await tester.drag(find.byType(ZamSwitch), const Offset(-20, 0));
        await tester.pumpAndSettle();
        expect(changes, [true]);
      });

      testWidgets('a drag that starts in the margin toggles it', (
        tester,
      ) async {
        final changes = <bool>[];
        await _pump(tester, _Host(changes: changes), platform: platform);

        final target = tester.getRect(find.byType(ZamSwitch));
        await tester.dragFrom(
          target.topLeft + const Offset(4, 2),
          const Offset(40, 0),
        );
        await tester.pumpAndSettle();
        expect(changes, [true]);
      });

      testWidgets('a value that flips back mid-slide settles on it', (
        tester,
      ) async {
        var value = true;
        late StateSetter setOuter;
        await _pump(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return Center(
                child: ZamSwitch(value: value, onChanged: (_) {}),
              );
            },
          ),
          platform: platform,
        );

        setOuter(() => value = false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        setOuter(() => value = true);
        await tester.pumpAndSettle();

        // Fully on paints the on track and the on thumb: white on iOS, and
        // the readable black or white on Android.
        final palette = testTheme.palette(Brightness.light);
        expect(
          _track.first,
          _upToThumb(platform, track: palette.primaryControl)..rrect(
            color: platform == ZamPlatform.ios
                ? ZamColorUtils.white
                : ZamColorUtils.readableOn(palette.primaryControl),
          ),
        );
      });

      testWidgets('Enter and Space toggle it while focused', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final changes = <bool>[];
        await _pump(
          tester,
          _Host(changes: changes, focusNode: focusNode),
          platform: platform,
        );

        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(changes, [true, false]);
      });

      testWidgets('reads as a toggle with its state and a tap action', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, const _Host(), platform: platform);

        expect(
          tester.getSemantics(find.bySemanticsLabel('Reminders')),
          isSemantics(
            label: 'Reminders',
            hasToggledState: true,
            isToggled: false,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );

        tester.semantics.tap(find.semantics.byLabel('Reminders'));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Reminders')),
          isSemantics(
            label: 'Reminders',
            hasToggledState: true,
            isToggled: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        handle.dispose();
      });

      testWidgets('a disabled switch ignores input and fades', (tester) async {
        final handle = tester.ensureSemantics();
        final changes = <bool>[];
        await _pump(
          tester,
          _Host(changes: changes, enabled: false),
          platform: platform,
        );

        await tester.tap(find.byType(ZamSwitch));
        expect(changes, isEmpty);
        final node = tester.getSemantics(find.bySemanticsLabel('Reminders'));
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.tap),
          isFalse,
        );
        final opacity = tester.widget<Opacity>(
          find.descendant(
            of: find.byType(ZamSwitch),
            matching: find.byType(Opacity),
          ),
        );
        expect(opacity.opacity, testTheme.opacities.disabled);
        handle.dispose();
      });

      testWidgets('slides in 200 ms, and at once with reduce motion', (
        tester,
      ) async {
        await _pump(tester, const _Host(), platform: platform);
        await tester.tap(find.byType(ZamSwitch));
        // One frame rebuilds with the new value, and the next starts the
        // thumb's ticker.
        await tester.pump();
        await tester.pump();
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(const Duration(milliseconds: 190));
        expect(tester.hasRunningAnimations, isTrue);
        // A simulation is done only once its time has passed.
        await tester.pump(const Duration(milliseconds: 11));
        expect(tester.hasRunningAnimations, isFalse);

        final changes = <bool>[];
        await _pump(
          tester,
          // A fresh host, so the switch starts off again.
          _Host(key: UniqueKey(), changes: changes),
          platform: platform,
          reduceMotion: true,
        );
        await tester.tap(find.byType(ZamSwitch));
        await tester.pump();
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        // The value flipped and the thumb already sits at its on end, at
        // full size, without another frame of motion.
        expect(changes, [true]);
        expect(tester.widget<ZamSwitch>(find.byType(ZamSwitch)).value, isTrue);
        expect(
          _track.first,
          _upToThumb(platform)..rrect(rrect: onThumbs[platform]),
        );
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pump(tester, const _Host(), platform: platform, textScale: 1.3);
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_track.first), tracks[platform]);
      });
    });
  }

  for (final (name, theme, mode) in [
    ('light', testTheme, ZamThemeMode.light),
    ('dark', testTheme, ZamThemeMode.dark),
    ('OLED', testTheme.copyWith(oled: true), ZamThemeMode.dark),
  ]) {
    for (final value in [false, true]) {
      testWidgets('the iOS thumb is white with a soft shadow in $name, '
          '${value ? 'on' : 'off'}', (tester) async {
        await tester.pumpWidget(
          ZamApp(
            theme: theme.copyWith(platform: ZamPlatform.ios),
            themeMode: mode,
            home: Center(
              child: ZamSwitch(value: value, onChanged: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The shadows paint below the thumb, then the thumb paints white.
        var pattern = paints
          ..rrect()
          ..rrect();
        for (final shadow in theme.shadows.switchThumb) {
          pattern = pattern..rrect(color: shadow.color);
        }
        pattern = pattern..rrect(color: ZamColorUtils.white);
        expect(_track.first, pattern);
      });
    }

    testWidgets('the Android on thumb keeps its Material 3 color in $name', (
      tester,
    ) async {
      await tester.pumpWidget(
        ZamApp(
          theme: theme.copyWith(platform: ZamPlatform.android),
          themeMode: mode,
          home: Center(child: ZamSwitch(value: true, onChanged: (_) {})),
        ),
      );
      await tester.pumpAndSettle();

      final palette = theme.palette(
        mode == ZamThemeMode.light ? Brightness.light : Brightness.dark,
      );
      final thumb = ZamColorUtils.readableOn(palette.primaryControl);
      expect(
        _track.first,
        paints
          ..rrect(color: palette.primaryControl)
          ..rrect(color: palette.primaryControl)
          ..rrect(color: thumb),
      );
      expect(
        ZamColorUtils.contrastRatio(thumb, palette.primaryControl),
        greaterThanOrEqualTo(4.5),
      );
    });
  }

  testWidgets('mirrors in right-to-left layouts', (tester) async {
    final changes = <bool>[];
    await tester.pumpApp(
      Directionality(
        textDirection: TextDirection.rtl,
        child: _Host(changes: changes),
      ),
      theme: testTheme.copyWith(platform: ZamPlatform.android),
    );

    // On is to the left, so a drag to the left turns it on.
    await tester.drag(find.byType(ZamSwitch), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(changes, [true]);
  });
}
