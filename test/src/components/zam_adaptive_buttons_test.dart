import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shad/shad.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/pump_app.dart';

const _long = 'A considerably long label that has to wrap inside its slot';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required ZamPlatform platform,
  double textScale = 1,
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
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
    theme: testTheme.copyWith(platform: platform),
  );
  await tester.pumpAndSettle();
}

Finder _inside(Type owner, Type type) =>
    find.descendant(of: find.byType(owner), matching: find.byType(type));

BorderRadiusGeometry? _buttonRadius(WidgetTester tester, Finder button) =>
    tester
        .widget<ShadDecorator>(
          find.descendant(of: button, matching: find.byType(ShadDecorator)),
        )
        .decoration!
        .border
        ?.radius;

int _buttonNodes(WidgetTester tester) => find.semantics
    .byPredicate(
      (node) =>
          !node.isMergedIntoParent &&
          node.getSemanticsData().flagsCollection.isButton,
    )
    .evaluate()
    .length;

// The opacity ZamPressable dims the content to on iOS.
double? _contentOpacity(WidgetTester tester, Finder owner) {
  final dims = find.descendant(
    of: owner,
    matching: find.byType(AnimatedOpacity),
  );
  if (dims.evaluate().isEmpty) return null;
  return tester.widget<AnimatedOpacity>(dims.first).opacity;
}

// The alpha of the state layer ZamPressable draws over the content.
double _layerAlpha(WidgetTester tester, Finder owner) {
  final layer = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: owner,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.position == DecorationPosition.foreground,
          ),
        )
        .first,
  );
  return (layer.decoration as BoxDecoration).color?.a ?? 0;
}

void main() {
  const largeHeights = {ZamPlatform.ios: 50.0, ZamPlatform.android: 56.0};

  for (final platform in ZamPlatform.values) {
    final metrics = ZamPlatformMetrics.of(platform);
    final theme = testTheme.copyWith(platform: platform);
    final ios = platform == ZamPlatform.ios;

    group('ZamButton on ${platform.name}', () {
      testWidgets('takes the platform height of each size', (tester) async {
        await _pump(
          tester,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final size in [
                ZamButtonSize.small,
                ZamButtonSize.medium,
                ZamButtonSize.large,
              ])
                ZamButton(label: size.name, size: size, onPressed: () {}),
            ],
          ),
          platform: platform,
        );

        double drawn(int index) =>
            tester.getSize(find.byType(ShadButton).at(index)).height;
        expect(drawn(0), metrics.compactButtonHeight);
        expect(drawn(1), metrics.buttonHeight);
        expect(drawn(2), largeHeights[platform]);
      });

      testWidgets('has the platform shape', (tester) async {
        await _pump(
          tester,
          Column(
            children: [
              ZamButton(
                label: 'Small',
                size: ZamButtonSize.small,
                onPressed: () {},
              ),
              ZamButton(label: 'Medium', onPressed: () {}),
              ZamButton(
                label: 'Large',
                size: ZamButtonSize.large,
                onPressed: () {},
              ),
            ],
          ),
          platform: platform,
        );

        final pill = theme.radius.pill;
        final medium = ios ? theme.radius.lg : pill;
        expect(_buttonRadius(tester, find.byType(ZamButton).at(0)), pill);
        expect(_buttonRadius(tester, find.byType(ZamButton).at(1)), medium);
        expect(_buttonRadius(tester, find.byType(ZamButton).at(2)), medium);
      });

      testWidgets('keeps a minimum tap target hit area', (tester) async {
        var taps = 0;
        await _pump(
          tester,
          ZamButton(
            label: 'Go',
            size: ZamButtonSize.small,
            onPressed: () => taps++,
          ),
          platform: platform,
        );

        final target = tester.getRect(find.byType(ZamButton));
        expect(target.height, metrics.minTapTarget);
        expect(
          tester.getSize(find.byType(ShadButton)).height,
          lessThan(metrics.minTapTarget),
        );
        // A tap in the margin above the drawn button still lands.
        await tester.tapAt(target.topCenter + const Offset(0, 2));
        expect(taps, 1);
      });

      testWidgets('labels use the label role, and large the headline role', (
        tester,
      ) async {
        await _pump(
          tester,
          Column(
            children: [
              ZamButton(label: 'Medium', onPressed: () {}),
              ZamButton(
                label: 'Large',
                size: ZamButtonSize.large,
                onPressed: () {},
              ),
            ],
          ),
          platform: platform,
        );

        final context = tester.element(find.text('Medium'));
        double size(String label) => tester
            .widget<RichText>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .fontSize!;
        expect(size('Medium'), theme.typography.label(context).fontSize);
        expect(size('Large'), theme.typography.headline(context).fontSize);
      });

      testWidgets('renders the platform press feedback', (tester) async {
        await _pump(
          tester,
          ZamButton(label: 'Press', onPressed: () {}),
          platform: platform,
        );

        final button = find.byType(ZamButton);
        final gesture = await tester.startGesture(tester.getCenter(button));
        await tester.pump();
        await tester.pump(metrics.pressDuration);
        if (ios) {
          expect(
            _contentOpacity(tester, button),
            metrics.pressedContentOpacity,
          );
          expect(_layerAlpha(tester, button), 0);
        } else {
          expect(_contentOpacity(tester, button), isNull);
          expect(_layerAlpha(tester, button), greaterThan(0));
        }
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets('is one labelled button node with a tap action', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await _pump(
          tester,
          ZamButton(label: 'Save', onPressed: () => taps++),
          platform: platform,
        );

        expect(_buttonNodes(tester), 1);
        expect(
          tester.getSemantics(find.byType(ZamButton)),
          isSemantics(
            label: 'Save',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        tester.semantics.tap(find.semantics.byLabel('Save'));
        expect(taps, 1);
        handle.dispose();
      });

      testWidgets('a full-width large button wraps at 1.3x text', (
        tester,
      ) async {
        await _pump(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ZamButton(
                  label: _long,
                  size: ZamButtonSize.large,
                  isExpanded: true,
                  onPressed: () {},
                ),
                ZamButton(label: 'Continue', onPressed: () {}),
                ZamAsyncButton(
                  label: 'Retry now',
                  size: ZamButtonSize.small,
                  onPressed: () async {},
                ),
              ],
            ),
          ),
          platform: platform,
          textScale: 1.3,
          width: 320,
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(ShadButton).first).width,
          320 - 32,
        );
        expect(
          tester.getSize(find.byType(ShadButton).first).height,
          greaterThan(largeHeights[platform]!),
        );
      });
    });

    group('ZamAsyncButton on ${platform.name}', () {
      testWidgets('takes the platform button height', (tester) async {
        await _pump(
          tester,
          ZamAsyncButton(label: 'Sync', onPressed: () async {}),
          platform: platform,
        );

        expect(
          tester.getSize(_inside(ZamAsyncButton, ShadButton)).height,
          metrics.buttonHeight,
        );
      });
    });

    group('ZamIconButton on ${platform.name}', () {
      testWidgets('draws the platform size inside the tap target', (
        tester,
      ) async {
        var taps = 0;
        await _pump(
          tester,
          ZamIconButton(
            icon: const SizedBox.square(dimension: 20),
            semanticLabel: 'More',
            onPressed: () => taps++,
          ),
          platform: platform,
        );

        final drawn = ios ? 44.0 : 40.0;
        expect(
          tester.getSize(_inside(ZamIconButton, ShadButton)),
          Size.square(drawn),
        );
        expect(
          tester.getSize(find.byType(ZamIconButton)),
          Size.square(metrics.minTapTarget),
        );
        expect(
          _buttonRadius(tester, find.byType(ZamIconButton)),
          ios ? theme.radius.lg : theme.radius.pill,
        );
        await tester.tapAt(
          tester.getRect(find.byType(ZamIconButton)).topLeft +
              const Offset(1, 1),
        );
        expect(taps, 1);
      });

      testWidgets('is one labelled button node', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          ZamIconButton(
            icon: const SizedBox.square(dimension: 20),
            semanticLabel: 'More',
            onPressed: () {},
          ),
          platform: platform,
        );

        expect(_buttonNodes(tester), 1);
        expect(
          tester.getSemantics(find.byType(ZamIconButton)),
          isSemantics(label: 'More', isButton: true, hasTapAction: true),
        );
        handle.dispose();
      });
    });

    group('ZamFilterPill on ${platform.name}', () {
      Finder pillBox() => find.descendant(
        of: find.byType(ZamFilterPill),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.position == DecorationPosition.background,
        ),
      );

      testWidgets('is a compact capsule inside the tap target', (
        tester,
      ) async {
        var taps = 0;
        await _pump(
          tester,
          ZamFilterPill(label: 'All', selected: false, onTap: () => taps++),
          platform: platform,
        );

        final box = tester.getSize(pillBox().first);
        expect(box.height, metrics.compactButtonHeight);
        expect(
          (tester.widget<DecoratedBox>(pillBox().first).decoration
                  as BoxDecoration)
              .borderRadius,
          theme.radius.pill,
        );
        final target = tester.getRect(find.byType(ZamFilterPill));
        expect(target.height, metrics.minTapTarget);
        await tester.tapAt(target.topCenter + const Offset(0, 1));
        expect(taps, 1);
      });

      testWidgets('reads as one selected button', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          ZamFilterPill(label: 'All', selected: true, onTap: () {}),
          platform: platform,
        );

        expect(_buttonNodes(tester), 1);
        expect(
          tester.getSemantics(find.byType(ZamFilterPill)),
          isSemantics(
            label: 'All',
            isButton: true,
            isFocusable: true,
            hasSelectedState: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        handle.dispose();
      });

      testWidgets('grows with its label at 1.3x text', (tester) async {
        await _pump(
          tester,
          ZamFilterPill(label: _long, selected: true, onTap: () {}),
          platform: platform,
          textScale: 1.3,
          width: 320,
        );

        expect(tester.takeException(), isNull);
      });
    });

    group('ZamCheckbox on ${platform.name}', () {
      testWidgets('draws the platform box inside the tap target', (
        tester,
      ) async {
        final changes = <bool>[];
        await _pump(
          tester,
          ZamCheckbox(value: false, onChanged: changes.add),
          platform: platform,
        );

        expect(
          tester.getSize(find.byType(ShadCheckbox)),
          Size.square(ios ? 22 : 18),
        );
        expect(
          tester.getSize(find.byType(ZamCheckbox)),
          Size.square(metrics.minTapTarget),
        );
        // Android circles the box with a 40 state layer.
        expect(
          tester.getSize(_inside(ZamCheckbox, ZamPressable)),
          Size.square(ios ? 22 : 40),
        );
        await tester.tapAt(
          tester.getRect(find.byType(ZamCheckbox)).topLeft + const Offset(1, 1),
        );
        expect(changes, [true]);
      });

      testWidgets('renders the platform press feedback', (tester) async {
        await _pump(
          tester,
          ZamCheckbox(value: false, onChanged: (_) {}),
          platform: platform,
        );

        final box = find.byType(ZamCheckbox);
        final gesture = await tester.startGesture(tester.getCenter(box));
        await tester.pump();
        await tester.pump(metrics.pressDuration);
        if (ios) {
          expect(_contentOpacity(tester, box), metrics.pressedContentOpacity);
        } else {
          expect(_layerAlpha(tester, box), greaterThan(0));
        }
        await gesture.up();
        await tester.pumpAndSettle();
      });

      testWidgets('shows a focus ring for the keyboard', (tester) async {
        await _pump(
          tester,
          ZamCheckbox(value: true, onChanged: (_) {}),
          platform: platform,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        final ring = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: _inside(ZamCheckbox, ZamPressable),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is DecoratedBox &&
                      widget.position == DecorationPosition.foreground,
                ),
              )
              .first,
        );
        expect((ring.decoration as BoxDecoration).border, isNotNull);
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pump(
          tester,
          Row(
            children: [
              ZamCheckbox(value: true, onChanged: (_) {}),
              const Expanded(child: Text(_long)),
            ],
          ),
          platform: platform,
          textScale: 1.3,
          width: 320,
        );

        expect(tester.takeException(), isNull);
      });
    });

    group('ZamFormField on ${platform.name}', () {
      testWidgets('sets help and error text in the footnote role', (
        tester,
      ) async {
        await _pump(
          tester,
          const Column(
            children: [
              ZamFormField(
                label: 'Name',
                description: 'Shown on your profile',
                child: ZamTextField(framed: true),
              ),
              ZamFormField(
                label: 'Email',
                error: 'Enter an email',
                child: ZamTextField(framed: true),
              ),
            ],
          ),
          platform: platform,
        );

        final context = tester.element(find.text('Name'));
        final footnote = theme.typography.footnote(context).fontSize;
        TextStyle style(String text) =>
            tester.widget<Text>(find.text(text)).style!;
        expect(style('Shown on your profile').fontSize, footnote);
        expect(style('Enter an email').fontSize, footnote);
        expect(
          style('Enter an email').color,
          theme.palette(Brightness.light).destructiveText,
        );
        expect(
          style('Name').fontSize,
          theme.typography.label(context).fontSize,
        );
        // The label sits above the field.
        expect(
          tester.getBottomLeft(find.text('Name')).dy,
          lessThan(tester.getTopLeft(find.byType(ZamTextField).first).dy),
        );
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pump(
          tester,
          const ZamFormField(
            label: _long,
            description: _long,
            isRequired: true,
            child: ZamTextField(framed: true, placeholderText: _long),
          ),
          platform: platform,
          textScale: 1.3,
          width: 320,
        );

        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a button keeps the hover layer on both platforms', (
    tester,
  ) async {
    for (final platform in ZamPlatform.values) {
      await _pump(
        tester,
        ZamButton(label: 'Hover', onPressed: () {}),
        platform: platform,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(ZamButton)));
      await tester.pumpAndSettle();
      expect(_layerAlpha(tester, find.byType(ZamButton)), greaterThan(0));
      await mouse.removePointer();
    }
  });
}
