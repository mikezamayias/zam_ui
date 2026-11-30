import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

/// Loads the kit's Open Runde faces from `assets/`, so text in tests measures
/// and paints as it does in an app. Call it from `setUpAll`.
Future<void> loadOpenRunde() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader(ZamTypographyTokens.openRunde);
  for (final face in ['Regular', 'Semibold']) {
    final bytes = File(
      'assets/fonts/open_runde/OpenRunde-$face.otf',
    ).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
