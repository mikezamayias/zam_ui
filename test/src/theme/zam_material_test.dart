// This test proves ZamApp installs no Material, so it imports the framework
// Material library on purpose.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

void main() {
  group('ZamApp', () {
    testWidgets('installs no Material, Material theme or localizations', (
      tester,
    ) async {
      late BuildContext home;
      await tester.pumpWidget(
        ZamApp(
          theme: testTheme,
          home: Builder(
            builder: (context) {
              home = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(Material.maybeOf(home), isNull);
      expect(home.findAncestorWidgetOfExactType<Theme>(), isNull);
      expect(
        Localizations.of<MaterialLocalizations>(home, MaterialLocalizations),
        isNull,
      );
    });
  });
}
