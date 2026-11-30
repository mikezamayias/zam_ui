import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The copyright notices (name ID 0) in a font file's `name` table.
List<String> _fontCopyrights(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final notices = <String>{};
  final tables = data.getUint16(4);
  for (var i = 0; i < tables; i++) {
    final record = 12 + 16 * i;
    if (String.fromCharCodes(bytes, record, record + 4) != 'name') continue;
    final table = data.getUint32(record + 8);
    final count = data.getUint16(table + 2);
    final strings = table + data.getUint16(table + 4);
    for (var j = 0; j < count; j++) {
      final entry = table + 6 + 12 * j;
      final platform = data.getUint16(entry);
      if (data.getUint16(entry + 6) != 0) continue;
      final length = data.getUint16(entry + 8);
      final start = strings + data.getUint16(entry + 10);
      // Unicode and Windows names are UTF-16BE, Mac names are single bytes.
      notices.add(
        platform == 1
            ? String.fromCharCodes(bytes, start, start + length)
            : String.fromCharCodes([
                for (var k = start; k < start + length; k += 2)
                  data.getUint16(k),
              ]),
      );
    }
  }
  return notices.toList();
}

/// The license entries of the app's NOTICES, as package names and text.
///
/// The build writes NOTICES.Z into every app's asset bundle, the test bundle
/// included. ServicesBinding reads it into the LicenseRegistry the same way:
/// entries split by 80 hyphens, the package names up to the first blank
/// line. flutter_test's binding does not register that reader, so this
/// reads the file itself.
Future<List<(List<String>, String)>> _notices() async {
  final bytes = await rootBundle.load('NOTICES.Z');
  final raw = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
  return [
    for (final entry in raw.split('\n${'-' * 80}\n'))
      if (entry.indexOf('\n\n') case final split when split >= 0)
        (entry.substring(0, split).split('\n'), entry.substring(split + 2)),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the Open Runde OFL and every font copyright reach the app', () async {
    final entries = (await _notices())
        .where((entry) => entry.$1.contains('Open Runde'))
        .toList();
    expect(entries, hasLength(1));
    final text = entries.single.$2;

    expect(
      text,
      contains(
        'This Font Software is licensed under the SIL Open Font License, '
        'Version 1.1.',
      ),
    );
    expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
    expect(text, contains('PERMISSION AND CONDITIONS'));

    final copyrights = <String>{
      for (final face in ['Regular', 'Semibold'])
        ..._fontCopyrights(
          File(
            'assets/fonts/open_runde/OpenRunde-$face.otf',
          ).readAsBytesSync(),
        ),
    };
    expect(copyrights, contains('Copyright 2023 Laurids Kern'));
    for (final copyright in copyrights) {
      expect(text, contains(copyright));
    }
    // Open Runde derives from Inter, whose notice the OFL keeps.
    expect(text, contains('Copyright (c) 2016 The Inter Project Authors'));
  });
}
