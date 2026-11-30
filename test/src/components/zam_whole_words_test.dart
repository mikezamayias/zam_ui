import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

/// One Greek word per text, so each finds one paragraph. The test font draws
/// every glyph as wide as the font size, so each is wider than the line at
/// 2x or 3.2x text and fits it at the default size.
const _headerTitle = 'Προφίλ';
const _headerSubtitle = 'Ειδοποιήσεις';
const _sectionTitle = 'Ταυτοποίηση';
const _sectionSubtitle = 'Αναζήτησης';
const _tileTitle = 'Συγχρονισμός';
const _tileSubtitle = 'καταχώρισης';
const _dialogTitle = 'Επιβεβαίωση';
const _dialogMessage = 'Αποσυνδεθήκατε επιτυχώς';
const _cancelAction = 'Ακύρωση';
const _deleteAction = 'Διαγραφή καταχώρισης';
const _toastTitle = 'Αποθηκεύτηκε';
const _toastDescription = 'Συγχρονίστηκαν';

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

/// No word of [text] breaks inside itself: its widest unbreakable run, at
/// the scale it is drawn at, fits the width it is given.
void _expectWholeWords(WidgetTester tester, String text) {
  final paragraph = _paragraph(tester, text);
  expect(
    paragraph.getMinIntrinsicWidth(double.infinity),
    lessThanOrEqualTo(paragraph.constraints.maxWidth),
    reason: '"$text" breaks inside a word',
  );
  // It never draws below the default size.
  expect(paragraph.textScaler.scale(10), greaterThanOrEqualTo(10));
}

Future<BuildContext> _pump(
  WidgetTester tester, {
  required ZamPlatform platform,
  required double textScale,
  Widget? body,
  ZamThemeData? theme,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  // The system text size, so dialogs and toasts above the page follow it.
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  late BuildContext context;
  await tester.pumpApp(
    Builder(
      builder: (inner) {
        context = inner;
        return body ?? const SizedBox.expand();
      },
    ),
    theme: theme ?? testTheme.copyWith(platform: platform),
  );
  return context;
}

void main() {
  for (final platform in ZamPlatform.values) {
    for (final textScale in [2.0, 3.2]) {
      group('whole words on ${platform.name} at ${textScale}x text', () {
        testWidgets('screen and section headers and list tiles', (
          tester,
        ) async {
          await _pump(
            tester,
            platform: platform,
            textScale: textScale,
            body: const SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZamScreenHeader(
                    title: _headerTitle,
                    subtitle: _headerSubtitle,
                  ),
                  ZamSectionHeader(
                    title: _sectionTitle,
                    subtitle: _sectionSubtitle,
                  ),
                  ZamListTile(title: _tileTitle, subtitle: _tileSubtitle),
                ],
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          for (final text in [
            _headerTitle,
            _headerSubtitle,
            _sectionTitle,
            _sectionSubtitle,
            _tileTitle,
            _tileSubtitle,
          ]) {
            _expectWholeWords(tester, text);
          }
        });

        testWidgets('dialogs', (tester) async {
          final context = await _pump(
            tester,
            platform: platform,
            textScale: textScale,
          );
          ZamDialog.showMessage(
            context: context,
            title: _dialogTitle,
            message: _dialogMessage,
          ).ignore();
          await tester.pumpAndSettle();

          _expectWholeWords(tester, _dialogTitle);
          _expectWholeWords(tester, _dialogMessage);
        });

        testWidgets('dialog actions', (tester) async {
          final context = await _pump(
            tester,
            platform: platform,
            textScale: textScale,
          );
          showZamDialog<void>(
            context: context,
            builder: (_) => ZamDialog(
              title: _dialogTitle,
              message: _dialogMessage,
              actions: [
                ZamDialogAction(label: _cancelAction, onPressed: () {}),
                ZamDialogAction(
                  label: _deleteAction,
                  destructive: true,
                  onPressed: () {},
                ),
              ],
            ),
          ).ignore();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          _expectWholeWords(tester, _cancelAction);
          _expectWholeWords(tester, _deleteAction);
          final cancel = tester.getRect(find.text(_cancelAction));
          final delete = tester.getRect(find.text(_deleteAction));
          // Labels that do not fit half the row stack, the cancel action at
          // the bottom under the iOS rules, and below the other one where
          // M3 wraps them.
          if (platform == ZamPlatform.ios) {
            expect(cancel.top, greaterThanOrEqualTo(delete.bottom));
          } else {
            expect(cancel.top, isNot(delete.top));
          }
        });

        testWidgets('toasts', (tester) async {
          final context = await _pump(
            tester,
            platform: platform,
            textScale: textScale,
          );
          ZamToast.show(
            context,
            title: _toastTitle,
            description: const Text(_toastDescription),
          );
          await tester.pumpAndSettle();

          _expectWholeWords(tester, _toastTitle);
          _expectWholeWords(tester, _toastDescription);
          await tester.pumpAndSettle(const Duration(seconds: 5));
        });
      });
    }
  }

  testWidgets('lowers the scale no further than the widest word needs', (
    tester,
  ) async {
    await _pump(
      tester,
      platform: ZamPlatform.android,
      textScale: 3.2,
      body: const ZamListTile(title: '$_tileTitle α'),
    );

    final paragraph = _paragraph(tester, '$_tileTitle α');
    final scale = paragraph.textScaler.scale(10) / 10;
    expect(scale, greaterThan(1));
    expect(scale, lessThan(3.2));
    // A hundredth more would no longer fit.
    final widest = paragraph.getMinIntrinsicWidth(double.infinity);
    expect(
      widest * (scale + 0.01) / scale,
      greaterThan(paragraph.constraints.maxWidth),
    );
  });

  testWidgets('keeps the default size for a word too wide even then', (
    tester,
  ) async {
    const word = 'Αντισυνταγματικότατοςαντισυνταγματικότατος';
    await _pump(
      tester,
      platform: ZamPlatform.android,
      textScale: 2,
      body: const ZamListTile(title: word),
    );

    expect(_paragraph(tester, word).textScaler.scale(10), 10);
  });

  testWidgets('lays out inside an IntrinsicHeight', (tester) async {
    await _pump(
      tester,
      platform: ZamPlatform.ios,
      textScale: 3.2,
      body: const Align(
        alignment: Alignment.topCenter,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 8),
              Expanded(
                child: ZamListTile(title: _tileTitle, subtitle: _tileSubtitle),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    _expectWholeWords(tester, _tileTitle);
    // The row is as tall as the tile's text needs.
    final tile = tester.getSize(find.byType(ZamListTile));
    final title = tester.getSize(find.text(_tileTitle));
    expect(tile.height, greaterThanOrEqualTo(title.height));
  });

  testWidgets('keeps the text scale when the words fit', (tester) async {
    await _pump(
      tester,
      platform: ZamPlatform.android,
      textScale: 2,
      body: const ZamListTile(title: 'Ναι'),
    );

    expect(_paragraph(tester, 'Ναι').textScaler.scale(10), 20);
  });

  group('ZamNavigationBar labels', () {
    // Healpen's Greek tabs on a 375 wide iPhone, in Open Runde.
    const labels = ['Γραφή', 'Ανάλυση', 'Ιστορικό', 'Ρυθμίσεις'];

    setUpAll(loadOpenRunde);

    Future<void> pumpBar(WidgetTester tester) async {
      await _pump(
        tester,
        platform: ZamPlatform.ios,
        textScale: 1.3,
        size: const Size(375, 812),
        theme: ZamThemeData(
          colors: testTheme.colors,
          icons: testTheme.icons,
          platform: ZamPlatform.ios,
        ),
        body: ZamScaffold(
          body: const SizedBox.expand(),
          bottomBar: ZamNavigationBar(
            selectedIndex: 3,
            onSelected: (_) {},
            destinations: [
              for (final label in labels)
                ZamNavigationDestination(
                  icon: const Icon(IconData(0xe88a, fontFamily: 'TestIcons')),
                  label: label,
                ),
            ],
          ),
        ),
      );
    }

    testWidgets('shrink to fit at 1.3x text instead of ellipsizing', (
      tester,
    ) async {
      await pumpBar(tester);

      for (final label in labels) {
        final paragraph = _paragraph(tester, label);
        expect(paragraph.didExceedMaxLines, isFalse, reason: label);
        expect(paragraph.textScaler.scale(10), greaterThanOrEqualTo(10));
        expect(paragraph.textScaler.scale(10), lessThanOrEqualTo(13));
      }
      // The selected SemiBold label is the one that needs to shrink.
      expect(
        _paragraph(tester, 'Ρυθμίσεις').textScaler.scale(10),
        lessThan(13),
      );
    });

    testWidgets('the tooltip shows the label at the full text size', (
      tester,
    ) async {
      await pumpBar(tester);

      await tester.longPress(find.text('Ρυθμίσεις'));
      await tester.pump(const Duration(milliseconds: 300));

      final tooltip = find.text('Ρυθμίσεις').last;
      expect(
        tester.renderObject<RenderParagraph>(tooltip).textScaler.scale(10),
        13,
      );
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });
  });
}
