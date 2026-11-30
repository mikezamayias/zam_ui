import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shad/shad.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/pump_app.dart';

const _long = 'A considerably long placeholder that has to fit its field';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required ZamPlatform platform,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 800);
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
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
    theme: testTheme.copyWith(platform: platform),
  );
  await tester.pumpAndSettle();
}

BoxDecoration _decoration(
  WidgetTester tester,
  Type owner,
  DecorationPosition position,
) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(owner),
                    matching: find.byWidgetPredicate(
                      (widget) =>
                          widget is DecoratedBox && widget.position == position,
                    ),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

Rect _boxRect(WidgetTester tester, Type owner) => tester.getRect(
  find
      .descendant(
        of: find.byType(owner),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.position == DecorationPosition.background,
        ),
      )
      .first,
);

double _fontSize(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .style
    .fontSize!;

void main() {
  const searchRadius = {ZamPlatform.ios: 10.0, ZamPlatform.android: 128.0};

  for (final platform in ZamPlatform.values) {
    final metrics = ZamPlatformMetrics.of(platform);
    final theme = testTheme.copyWith(platform: platform);
    final ios = platform == ZamPlatform.ios;

    group('ZamTextField on ${platform.name}', () {
      testWidgets('types in the body role', (tester) async {
        await _pump(tester, const ZamTextField(), platform: platform);

        final context = tester.element(find.byType(ZamTextField));
        expect(
          _fontSize(tester, find.byType(ZamTextField)),
          theme.typography.body(context).fontSize,
        );
      });

      testWidgets('stays unstyled unless framed', (tester) async {
        await _pump(tester, const ZamTextField(), platform: platform);

        expect(
          tester.getSize(find.byType(ZamTextField)).height,
          lessThan(metrics.fieldHeight),
        );
      });

      testWidgets('framed, draws the field box at the platform height', (
        tester,
      ) async {
        await _pump(
          tester,
          const ZamTextField(framed: true, placeholderText: 'Name'),
          platform: platform,
        );

        expect(
          tester.getSize(find.byType(ZamTextField)).height,
          metrics.fieldHeight,
        );
        final box = _decoration(
          tester,
          ZamTextField,
          DecorationPosition.background,
        );
        expect(box.borderRadius, theme.radius.md);
        expect(
          box.border,
          Border.fromBorderSide(
            theme.strokes.border(theme.palette(Brightness.light).mutedControl),
          ),
        );
        // The text starts at the platform's side padding.
        final field = tester.getRect(find.byType(ZamTextField));
        final text = tester.getRect(find.byType(EditableText));
        expect(text.left - field.left, ios ? 12 : 16);
        expect(text.center.dy, closeTo(field.center.dy, 0.5));
      });

      testWidgets('framed, a tap in the padding focuses it and shows a ring', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await _pump(
          tester,
          ZamTextField(framed: true, focusNode: focusNode),
          platform: platform,
        );

        final field = tester.getRect(find.byType(ZamTextField));
        await tester.tapAt(field.topLeft + const Offset(4, 4));
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);
        final ring = _decoration(
          tester,
          ZamTextField,
          DecorationPosition.foreground,
        );
        expect(
          (ring.border! as Border).top.color,
          theme.palette(Brightness.light).ring,
        );
      });

      testWidgets('framed, keeps one labelled text field node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          const ZamTextField(
            framed: true,
            semanticsLabel: 'Name',
            placeholderText: 'Your name',
          ),
          platform: platform,
        );

        expect(
          tester.getSemantics(find.byType(EditableText)),
          isSemantics(
            label: 'Name',
            hint: 'Your name',
            isTextField: true,
            hasTapAction: true,
          ),
        );
        handle.dispose();
      });

      testWidgets('framed, grows instead of clipping at 1.3x text', (
        tester,
      ) async {
        await _pump(
          tester,
          const ZamTextField(framed: true, placeholderText: _long),
          platform: platform,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        final line = tester.getSize(find.text(_long)).height;
        expect(
          tester.getSize(find.byType(ZamTextField)).height,
          greaterThanOrEqualTo(line),
        );
      });
    });

    group('ZamSearchField on ${platform.name}', () {
      Widget field({TextEditingController? controller}) => ZamSearchField(
        semanticsLabel: 'Search',
        clearSemanticsLabel: 'Clear search',
        placeholderText: 'Search tokens',
        controller: controller,
      );

      testWidgets('draws the platform box inside the tap target', (
        tester,
      ) async {
        await _pump(tester, field(), platform: platform);

        final box = _boxRect(tester, ZamSearchField);
        expect(box.height, metrics.searchFieldHeight);
        expect(
          _decoration(
            tester,
            ZamSearchField,
            DecorationPosition.background,
          ).borderRadius,
          BorderRadius.circular(searchRadius[platform]!),
        );
        expect(
          tester.getSize(find.byType(ZamSearchField)).height,
          ios ? metrics.minTapTarget : metrics.searchFieldHeight,
        );
        final icon = tester.widget<Icon>(find.byIcon(theme.icons.search!));
        expect(icon.size, ios ? theme.sizes.iconMd : theme.sizes.iconXl);
        final context = tester.element(find.byType(ZamSearchField));
        expect(
          _fontSize(tester, find.byType(ZamSearchField)),
          theme.typography.body(context).fontSize,
        );
      });

      testWidgets('a tap above the box focuses the field', (tester) async {
        await _pump(tester, field(), platform: platform);

        final target = tester.getRect(find.byType(ZamSearchField));
        await tester.tapAt(target.topCenter + const Offset(0, 1));
        await tester.pump();
        final editable = tester.state<EditableTextState>(
          find.byType(EditableText),
        );
        expect(editable.widget.focusNode.hasFocus, isTrue);
      });

      testWidgets('the clear button keeps the minimum tap target', (
        tester,
      ) async {
        final controller = TextEditingController(text: 'dart');
        addTearDown(controller.dispose);
        await _pump(tester, field(controller: controller), platform: platform);

        final clear = find.descendant(
          of: find.byType(ZamSearchField),
          matching: find.byType(ZamPressable),
        );
        // As wide as the tap target and as tall as the hit area.
        expect(
          tester.getSize(clear),
          Size(
            metrics.minTapTarget,
            ios ? metrics.minTapTarget : metrics.searchFieldHeight,
          ),
        );
        await tester.tap(clear);
        await tester.pump();
        expect(controller.text, isEmpty);
      });

      testWidgets('grows instead of clipping at 1.3x text', (tester) async {
        final controller = TextEditingController(text: 'dart');
        addTearDown(controller.dispose);
        await _pump(
          tester,
          field(controller: controller),
          platform: platform,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        final text = tester.getRect(find.byType(EditableText));
        final box = _boxRect(tester, ZamSearchField);
        expect(box.top, lessThanOrEqualTo(text.top));
        expect(box.bottom, greaterThanOrEqualTo(text.bottom));
      });
    });

    group('ZamSelect on ${platform.name}', () {
      Widget select({String? value}) => ZamSelect<String>(
        options: const [
          ZamSelectOption(value: 'a', label: 'Alpha'),
          ZamSelectOption(value: 'b', label: 'Beta'),
        ],
        value: value,
        placeholder: 'Pick one',
        semanticLabel: 'Letter',
        onChanged: (_) {},
      );

      testWidgets('the trigger matches the framed field', (tester) async {
        await _pump(
          tester,
          Column(
            children: [
              select(),
              const ZamTextField(framed: true),
            ],
          ),
          platform: platform,
        );

        final trigger = tester.getSize(find.byType(ShadSelect<String>));
        expect(trigger.height, metrics.fieldHeight);
        expect(
          trigger.height,
          tester.getSize(find.byType(ZamTextField)).height,
        );
        final context = tester.element(find.text('Pick one'));
        final placeholder = DefaultTextStyle.of(context).style;
        expect(placeholder.fontSize, theme.typography.body(context).fontSize);
        expect(
          placeholder.color,
          theme.palette(Brightness.light).placeholderText,
        );
      });

      testWidgets('options keep the minimum tap target', (tester) async {
        await _pump(tester, select(value: 'a'), platform: platform);

        await tester.tap(find.byType(ZamSelect<String>));
        await tester.pumpAndSettle();
        final option = find.byType(ShadOption<String>).first;
        expect(
          tester.getSize(option).height,
          greaterThanOrEqualTo(metrics.minTapTarget),
        );
        final context = tester.element(find.text('Alpha').first);
        expect(
          DefaultTextStyle.of(context).style.fontSize,
          theme.typography.body(context).fontSize,
        );
      });

      testWidgets('reads as one button with its value', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, select(value: 'b'), platform: platform);

        expect(
          find.semantics.byPredicate(
            (node) =>
                node.label == 'Letter' &&
                node.value == 'Beta' &&
                node.getSemanticsData().flagsCollection.isButton,
          ),
          findsOne,
        );
        handle.dispose();
      });

      testWidgets('does not overflow at 1.3x text', (tester) async {
        await _pump(
          tester,
          select(value: 'a'),
          platform: platform,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
      });
    });
  }
}
