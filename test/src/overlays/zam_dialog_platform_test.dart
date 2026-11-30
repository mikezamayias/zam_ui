import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';
import 'overlay_test_support.dart';

const _icon = IconData(0xe000, fontFamily: 'TestIcons');

Finder get _surface => find.descendant(
  of: find.byType(ZamDialogSurface),
  matching: find.byType(ClipRRect),
);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance() + 0.05;
  final lb = b.computeLuminance() + 0.05;
  return la > lb ? la / lb : lb / la;
}

Future<void> _show(
  WidgetTester tester,
  ZamPlatform platform,
  List<Widget> Function(BuildContext context) actions, {
  Size size = const Size(800, 600),
  double textScale = 1,
  String title = 'Delete note?',
  String message = 'This cannot be undone.',
  IconData? icon,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final host = OverlayHost(tester);
  await host.pump(
    theme: themeFor(platform),
    wrap: (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child,
      ),
    ),
  );
  unawaited(
    showZamDialog<void>(
      context: host.context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: ZamDialog(
          title: title,
          message: message,
          icon: icon,
          actions: actions(context),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<Widget> _two(BuildContext context) => [
  ZamDialogAction(label: 'Cancel', onPressed: () {}),
  ZamDialogAction(label: 'Delete', isDefault: true, onPressed: () {}),
];

Rect _action(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.text(label), matching: find.byType(ZamPressable))
      .first,
);

void main() {
  group('ZamDialog on iOS', () {
    const platform = ZamPlatform.ios;

    testWidgets('is a 270 wide alert with radius 14 and centered text', (
      tester,
    ) async {
      await _show(tester, platform, _two);
      final theme = themeFor(platform);
      final context = tester.element(find.text('Delete note?'));

      expect(tester.getSize(_surface).width, 270);
      expect(
        tester.widget<ClipRRect>(_surface).borderRadius,
        BorderRadius.circular(14),
      );
      final title = tester.widget<Text>(find.text('Delete note?'));
      expect(title.textAlign, TextAlign.center);
      expect(
        title.style!.fontSize,
        theme.typography.headline(context).fontSize,
      );
      final message = tester.widget<Text>(find.text('This cannot be undone.'));
      expect(message.textAlign, TextAlign.center);
      expect(
        message.style!.fontSize,
        theme.typography.footnote(context).fontSize,
      );
      expect(
        tester.getRect(find.text('Delete note?')).top -
            tester.getRect(_surface).top,
        20,
      );
    });

    testWidgets('puts two actions in one row split by a hairline, cancel '
        'first and the default in SemiBold', (tester) async {
      await _show(tester, platform, _two);
      final surface = tester.getRect(_surface);
      final cancel = _action(tester, 'Cancel');
      final delete = _action(tester, 'Delete');

      expect(cancel.top, delete.top);
      expect(cancel.left, surface.left);
      expect(delete.right, surface.right);
      expect(cancel.width, closeTo(delete.width, 0.01));
      expect(cancel.height, greaterThanOrEqualTo(45));
      expect(delete.bottom, surface.bottom);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is ZamDivider && widget.vertical,
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Delete')).style!.fontWeight,
        FontWeight.w600,
      );
      expect(
        tester.widget<Text>(find.text('Cancel')).style!.fontWeight,
        FontWeight.w400,
      );
    });

    testWidgets('stacks two actions whose labels do not fit, cancel at the '
        'bottom', (tester) async {
      await _show(
        tester,
        platform,
        (_) => [
          ZamDialogAction(label: 'Keep the draft for later', onPressed: () {}),
          ZamDialogAction(label: 'Delete everything now', onPressed: () {}),
        ],
      );
      final keep = _action(tester, 'Keep the draft for later');
      final delete = _action(tester, 'Delete everything now');

      expect(keep.width, 270);
      expect(delete.width, 270);
      expect(keep.top, greaterThan(delete.top));
    });

    testWidgets('stacks three actions', (tester) async {
      await _show(
        tester,
        platform,
        (_) => [
          ZamDialogAction(label: 'Cancel', onPressed: () {}),
          ZamDialogAction(label: 'Save', onPressed: () {}),
          ZamDialogAction(
            label: 'Discard',
            destructive: true,
            onPressed: () {},
          ),
        ],
      );
      final tops = [
        for (final label in ['Discard', 'Save', 'Cancel'])
          _action(tester, label).top,
      ];

      expect(tops, orderedEquals([...tops]..sort()));
      expect(find.byType(ZamDivider), findsNWidgets(3));
    });
  });

  group('ZamDialog on Android', () {
    const platform = ZamPlatform.android;

    testWidgets('is a 280 to 560 wide M3 dialog with radius 28 and '
        'leading-aligned text', (tester) async {
      await _show(tester, platform, _two);
      final theme = themeFor(platform);
      final context = tester.element(find.text('Delete note?'));
      final surface = tester.getRect(_surface);

      expect(surface.width, 560);
      expect(
        tester.widget<ClipRRect>(_surface).borderRadius,
        BorderRadius.circular(28),
      );
      final title = tester.widget<Text>(find.text('Delete note?'));
      expect(title.textAlign, TextAlign.start);
      expect(title.style!.fontSize, theme.typography.title(context).fontSize);
      expect(tester.getRect(find.text('Delete note?')).left, surface.left + 24);
      expect(tester.getRect(find.text('Delete note?')).top, surface.top + 24);
      expect(
        tester
            .widget<Text>(find.text('This cannot be undone.'))
            .style!
            .fontSize,
        theme.typography.body(context).fontSize,
      );
    });

    testWidgets('puts text actions at the trailing edge, 40 tall in a 48 '
        'target', (tester) async {
      await _show(tester, platform, _two);
      final surface = tester.getRect(_surface);
      final cancel = _action(tester, 'Cancel');
      final delete = _action(tester, 'Delete');

      expect(cancel.right, lessThan(delete.left));
      expect(cancel.center.dy, delete.center.dy);
      expect(cancel.height, 40);
      expect(delete.right, surface.right - 24);
      expect(surface.bottom - delete.bottom, 24 + 4);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    testWidgets('a tap beside the button still lands in its target', (
      tester,
    ) async {
      var taps = 0;
      await _show(
        tester,
        platform,
        (_) => [ZamDialogAction(label: 'OK', onPressed: () => taps++)],
      );
      final ok = _action(tester, 'OK');

      await tester.tapAt(ok.topCenter - const Offset(0, 3));
      expect(taps, 1);
    });

    testWidgets('wraps actions that do not fit on one line', (tester) async {
      await _show(
        tester,
        platform,
        (_) => [
          ZamDialogAction(
            label: 'Keep the draft somewhere safe for later',
            onPressed: () {},
          ),
          ZamDialogAction(
            label: 'Delete every draft and note right now',
            onPressed: () {},
          ),
        ],
        size: const Size(360, 640),
      );
      final keep = _action(tester, 'Keep the draft somewhere safe for later');
      final delete = _action(tester, 'Delete every draft and note right now');

      expect(delete.top, greaterThan(keep.top));
      expect(keep.right, closeTo(delete.right, 0.01));
    });
  });

  for (final platform in ZamPlatform.values) {
    group('ZamDialog on ${platform.name}', () {
      final ios = platform == ZamPlatform.ios;
      for (final icon in [null, _icon]) {
        final iconName = icon == null ? 'without' : 'with';
        // iOS centers the whole alert. M3 centers an icon and the title
        // under it, and keeps the supporting text leading.
        final titleAlign = ios || icon != null
            ? TextAlign.center
            : TextAlign.start;
        final messageAlign = ios ? TextAlign.center : TextAlign.start;
        testWidgets('$iconName an icon has a ${titleAlign.name} title and a '
            '${messageAlign.name} message', (tester) async {
          await _show(tester, platform, _two, icon: icon);

          expect(
            tester.widget<Text>(find.text('Delete note?')).textAlign,
            titleAlign,
          );
          expect(
            tester.widget<Text>(find.text('This cannot be undone.')).textAlign,
            messageAlign,
          );
          if (icon != null) {
            expect(
              tester.getCenter(find.byIcon(icon)).dx,
              closeTo(tester.getCenter(_surface).dx, 0.01),
            );
          }
        });
      }

      testWidgets('has no close button, names the route and exposes its '
          'actions', (tester) async {
        final semantics = tester.ensureSemantics();
        var result = '';
        await _show(
          tester,
          platform,
          (context) => [
            ZamDialogAction(
              label: 'Cancel',
              onPressed: () => result = 'cancel',
            ),
            ZamDialogAction(
              label: 'Delete',
              destructive: true,
              onPressed: () => result = 'delete',
            ),
          ],
        );

        expect(
          find.semantics.byPredicate((node) => node.flagsCollection.isButton),
          findsNWidgets(2),
        );
        expect(
          find.semantics.byPredicate(
            (node) =>
                node.flagsCollection.namesRoute &&
                node.label.contains('Delete note?'),
          ),
          findsOneWidget,
        );
        tester.semantics.tap(buttonsLabeled('Delete'));
        expect(result, 'delete');
        semantics.dispose();
      });

      testWidgets('scrolls its text at 1.3x on a small phone and keeps the '
          'actions in view', (tester) async {
        final long = List.filled(40, 'A long message line.').join(' ');
        await _show(
          tester,
          platform,
          _two,
          size: const Size(320, 480),
          textScale: 1.3,
          title: 'A title long enough to wrap onto a second line',
          message: long,
        );

        expect(tester.takeException(), isNull);
        expect(_action(tester, 'Delete').bottom, lessThanOrEqualTo(480));
      });

      testWidgets('showConfirmation lays out cancel first and confirms', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(400, 800);
        addTearDown(tester.view.reset);
        final host = OverlayHost(tester);
        await host.pump(theme: themeFor(platform));
        bool? result;
        unawaited(
          ZamDialog.showConfirmation(
            context: host.context,
            title: 'Delete',
            message: 'Sure?',
            // Short labels fit one iOS row in the square test font.
            cancelText: 'No',
            confirmText: 'Yes',
            destructive: true,
          ).then((value) => result = value),
        );
        await tester.pumpAndSettle();

        expect(
          _action(tester, 'No').left,
          lessThan(_action(tester, 'Yes').left),
        );
        final confirm = tester.widget<Text>(find.text('Yes'));
        final palette = tester.element(find.text('Yes')).zamPalette;
        expect(confirm.style!.color, palette.destructiveText);
        expect(
          tester.widget<Text>(find.text('No')).style!.color,
          palette.primaryText,
        );
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      });

      for (final (name, theme, brightness) in [
        ('light', testTheme, Brightness.light),
        ('dark', testTheme, Brightness.dark),
        ('OLED', testTheme.copyWith(oled: true), Brightness.dark),
      ]) {
        // The accent label takes palette.primaryText, whose contrast the app
        // sets through ZamSurfaceColors.primaryText. The kit's own roles must
        // pass on their own.
        test('destructive labels reach 4.5:1 on the card in $name', () {
          final palette = theme.palette(brightness);
          expect(
            _contrast(palette.destructiveText, palette.card),
            greaterThanOrEqualTo(4.5),
          );
        });
      }
    });
  }
}
